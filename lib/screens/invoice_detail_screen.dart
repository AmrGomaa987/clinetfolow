import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/models/invoice.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/models/transaction_item.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/transaction_item_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final String invoiceId;
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  final _invoiceService = InvoiceService();
  final _transactionService = TransactionService();
  final _itemService = TransactionItemService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  
  Invoice? _invoice;
  CRMTransaction? _transaction;
  List<TransactionItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
  }

  Future<void> _loadInvoice() async {
    setState(() => _isLoading = true);
    final invoice = await _invoiceService.getById(widget.invoiceId);
    if (invoice != null) {
      final transaction = await _transactionService.getById(invoice.transactionId);
      final items = await _itemService.getByTransactionId(invoice.transactionId);
      setState(() {
        _invoice = invoice;
        _transaction = transaction;
        _items = items;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsPaid() async {
    if (_invoice == null) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Paid'),
        content: const Text('Mark this invoice as paid?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mark as Paid'),
          ),
        ],
      ),
    );

    if (confirmed == true && _invoice != null) {
      final updated = await _invoiceService.update(
        _invoice!.copyWith(
          status: 'paid',
          paidDate: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      if (updated != null) {
        setState(() => _invoice = updated);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice marked as paid'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_invoice == null || _transaction == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice Details')),
        body: const Center(child: Text('Invoice not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice ${_invoice!.invoiceNumber}'),
        actions: [
          if (!_invoice!.isPaid)
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              tooltip: 'Mark as Paid',
              onPressed: _markAsPaid,
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Invoice',
            onPressed: () => _deleteInvoice(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Invoice Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Invoice ${_invoice!.invoiceNumber}',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Date: ${dateFormat.format(_invoice!.createdAt)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Due Date: ${dateFormat.format(_invoice!.dueDate)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _invoice!.isPaid
                                ? AppColors.success.withValues(alpha: 0.1)
                                : _invoice!.isOverdue
                                    ? AppColors.error.withValues(alpha: 0.1)
                                    : AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _invoice!.isPaid
                                ? 'Paid'
                                : _invoice!.isOverdue
                                    ? 'Overdue'
                                    : 'Unpaid',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _invoice!.isPaid
                                  ? AppColors.success
                                  : _invoice!.isOverdue
                                      ? AppColors.error
                                      : AppColors.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_invoice!.paidDate != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Paid on: ${dateFormat.format(_invoice!.paidDate!)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Customer/Company Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill To',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder(
                      future: _loadBillToInfo(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Text(
                            snapshot.data as String,
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        return const Text('Loading...');
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Transaction Items
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Items',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (_items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('No items found')),
                      )
                    else
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FlexColumnWidth(1),
                          2: FlexColumnWidth(1),
                          3: FlexColumnWidth(1),
                          4: FlexColumnWidth(1.5),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                            ),
                            children: [
                              _buildTableHeader('Item'),
                              _buildTableHeader('Qty'),
                              _buildTableHeader('Unit'),
                              _buildTableHeader('Price'),
                              _buildTableHeader('Total'),
                            ],
                          ),
                          ..._items.map((item) => TableRow(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(item.itemName),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(item.quantity.toString()),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(item.unitType),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(currencyFormat.format(item.pricePerItem)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  currencyFormat.format(item.totalPrice),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          )),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Subtotal:',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          currencyFormat.format(_items.fold(0.0, (sum, item) => sum + item.totalPrice)),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Amount:',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          currencyFormat.format(_invoice!.totalAmount),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.royalBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            if (_invoice!.notes != null && _invoice!.notes!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(_invoice!.notes!),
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

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<String> _loadBillToInfo() async {
    if (_transaction == null) return 'Unknown';
    
    if (_transaction!.customerId != null) {
      final customer = await _customerService.getById(_transaction!.customerId!);
      return customer?.name ?? 'Unknown Customer';
    } else if (_transaction!.buyerCompanyId != null) {
      final company = await _companyService.getById(_transaction!.buyerCompanyId!);
      return company?.name ?? 'Unknown Company';
    } else if (_transaction!.sellerCompanyId != null) {
      final company = await _companyService.getById(_transaction!.sellerCompanyId!);
      return company?.name ?? 'Unknown Company';
    }
    return 'Unknown';
  }

  Future<void> _deleteInvoice() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Are you sure you want to delete invoice ${_invoice?.invoiceNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && _invoice != null) {
      try {
        await _invoiceService.delete(_invoice!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete invoice: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

