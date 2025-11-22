import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/transaction_item_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/models/transaction_item.dart';
import 'package:clientflow/models/invoice.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/transaction_form_sheet.dart';
import 'package:clientflow/screens/invoice_detail_screen.dart';
import 'package:intl/intl.dart';

class TransactionDetailScreen extends StatefulWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final _transactionService = TransactionService();
  final _itemService = TransactionItemService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  final _invoiceService = InvoiceService();
  
  CRMTransaction? _transaction;
  List<TransactionItem> _items = [];
  Invoice? _invoice;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    setState(() => _isLoading = true);
    final transaction = await _transactionService.getById(widget.transactionId);
    if (transaction != null) {
      final items = await _itemService.getByTransactionId(widget.transactionId);
      final invoice = await _invoiceService.getByTransactionId(widget.transactionId);
      setState(() {
        _transaction = transaction;
        _items = items;
        _invoice = invoice;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_transaction == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.lightTextSecondary),
              const SizedBox(height: 16),
              Text('Transaction not found', style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat('MMM dd, yyyy');
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: Text('Transaction ${_transaction!.id.substring(0, 8)}'),
        actions: [
          IconButton(
            onPressed: () async {
              final changed = await showFormSheet<bool>(
                context,
                TransactionFormSheet(initial: _transaction),
              );
              if (changed == true && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction updated')));
                _loadTransaction();
              }
            },
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Transaction',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transaction Information', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 24),
                    _buildInfoRow('Transaction ID', _transaction!.id),
                    _buildInfoRow('Date', dateFormat.format(_transaction!.transactionDate)),
                    _buildInfoRow('Payment Type', _transaction!.paymentType),
                    _buildInfoRow('Total Amount', currencyFormat.format(_transaction!.totalAmount)),
                    if (_transaction!.depositAmount > 0)
                      _buildInfoRow('Deposit Amount', currencyFormat.format(_transaction!.depositAmount)),
                    if (_transaction!.installmentPerMonth > 0)
                      _buildInfoRow('Installment per Month', currencyFormat.format(_transaction!.installmentPerMonth)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FutureBuilder(
              future: _loadParticipants(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final data = snapshot.data as Map<String, String?>;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Participants', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 24),
                          if (data['customer'] != null)
                            _buildInfoRow('Customer', data['customer']!),
                          if (data['seller'] != null)
                            _buildInfoRow('Seller Company', data['seller']!),
                          if (data['buyer'] != null)
                            _buildInfoRow('Buyer Company', data['buyer']!),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            if (_items.isNotEmpty) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Transaction Items', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 24),
                      ..._items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.itemName, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Text('${item.quantity} ${item.unitType} × ${currencyFormat.format(item.pricePerItem)}', 
                                    style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Text(currencyFormat.format(item.totalPrice), 
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ],
            if (_invoice != null) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Linked Invoice', style: Theme.of(context).textTheme.titleLarge),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => InvoiceDetailScreen(invoiceId: _invoice!.id),
                                ),
                              );
                            },
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('View Invoice'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow('Invoice Number', _invoice!.invoiceNumber),
                      _buildInfoRow('Amount', currencyFormat.format(_invoice!.totalAmount)),
                      _buildInfoRow('Due Date', dateFormat.format(_invoice!.dueDate)),
                      _buildInfoRow('Status', _invoice!.status),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<Map<String, String?>> _loadParticipants() async {
    final result = <String, String?>{};
    
    if (_transaction!.customerId != null) {
      final customer = await _customerService.getById(_transaction!.customerId!);
      result['customer'] = customer?.name;
    }
    
    if (_transaction!.sellerCompanyId != null) {
      final seller = await _companyService.getById(_transaction!.sellerCompanyId!);
      result['seller'] = seller?.name;
    }
    
    if (_transaction!.buyerCompanyId != null) {
      final buyer = await _companyService.getById(_transaction!.buyerCompanyId!);
      result['buyer'] = buyer?.name;
    }
    
    return result;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.lightTextSecondary)),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

