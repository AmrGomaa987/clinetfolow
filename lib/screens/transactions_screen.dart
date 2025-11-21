import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/transaction_form_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _transactionService = TransactionService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  List<CRMTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions = await _transactionService.getAll();
    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Transactions', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.filter_list, size: 20),
                label: Text('Filter'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(context, const TransactionFormSheet());
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction created')));
                    _loadTransactions();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('New Transaction'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: _isLoading
                ? Padding(padding: const EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                : _buildTransactionTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTable() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).brightness == Brightness.dark ? AppColors.darkElevated : AppColors.lightCard,
        ),
        columns: [
          DataColumn(label: Text('ID', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Customer', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Company', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Date', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Payment Type', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Total Amount', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _transactions.map((txn) {
          return DataRow(
            cells: [
              DataCell(Text(txn.id.substring(0, 8), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                FutureBuilder(
                  future: _customerService.getById(txn.customerId),
                  builder: (context, snapshot) {
                    final name = snapshot.data?.name ?? 'Loading...';
                    return Text(name, style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _companyService.getById(txn.companyId),
                  builder: (context, snapshot) {
                    final name = snapshot.data?.name ?? 'Loading...';
                    return Text(name, style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
              ),
              DataCell(Text(dateFormat.format(txn.transactionDate), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPaymentTypeColor(txn.paymentType).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    txn.paymentType,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _getPaymentTypeColor(txn.paymentType),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  currencyFormat.format(txn.totalAmount),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.visibility_outlined, size: 20, color: AppColors.royalBlue),
                      tooltip: 'View Details',
                    ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(context, TransactionFormSheet(initial: txn));
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction updated')));
                          _loadTransactions();
                        }
                      },
                      icon: Icon(Icons.edit_outlined, size: 20, color: AppColors.info),
                      tooltip: 'Edit',
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Color _getPaymentTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'cash':
        return AppColors.success;
      case 'installment':
        return AppColors.info;
      case 'advance':
        return AppColors.warning;
      case 'mixed':
        return Colors.purple;
      default:
        return AppColors.royalBlue;
    }
  }
}
