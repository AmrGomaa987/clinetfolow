import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/transaction_form_sheet.dart';
import 'package:clientflow/screens/transaction_detail_screen.dart';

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
  List<CRMTransaction> _filteredTransactions = [];
  bool _isLoading = true;
  String? _selectedPaymentType;
  DateTime? _startDate;
  DateTime? _endDate;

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
      _applyFilters();
      _isLoading = false;
    });
  }

  void _applyFilters() {
    var filtered = _transactions;
    
    if (_selectedPaymentType != null && _selectedPaymentType!.isNotEmpty) {
      filtered = filtered.where((t) => t.paymentType == _selectedPaymentType).toList();
    }
    
    if (_startDate != null) {
      filtered = filtered.where((t) => t.transactionDate.isAfter(_startDate!.subtract(const Duration(days: 1)))).toList();
    }
    
    if (_endDate != null) {
      filtered = filtered.where((t) => t.transactionDate.isBefore(_endDate!.add(const Duration(days: 1)))).toList();
    }
    
    setState(() {
      _filteredTransactions = filtered;
    });
  }

  Future<void> _showFilterDialog() async {
    final paymentTypes = ['Cash', 'Installment', 'Advance', 'Mixed'];
    String? selectedType = _selectedPaymentType;
    DateTime? start = _startDate;
    DateTime? end = _endDate;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Transactions'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(labelText: 'Payment Type'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Types')),
                      ...paymentTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))),
                    ],
                    onChanged: (value) {
                      setDialogState(() => selectedType = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Start Date'),
                    subtitle: Text(start != null ? DateFormat('MMM dd, yyyy').format(start!) : 'Select date'),
                    trailing: Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: start ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: end ?? DateTime.now(),
                      );
                      if (date != null) {
                        setDialogState(() => start = date);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text('End Date'),
                    subtitle: Text(end != null ? DateFormat('MMM dd, yyyy').format(end!) : 'Select date'),
                    trailing: Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: end ?? (start ?? DateTime.now()),
                        firstDate: start ?? DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setDialogState(() => end = date);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, {'clear': true}),
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, {
              'paymentType': selectedType,
              'startDate': start,
              'endDate': end,
            }),
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    if (result != null) {
      if (result['clear'] == true) {
        setState(() {
          _selectedPaymentType = null;
          _startDate = null;
          _endDate = null;
        });
      } else {
        setState(() {
          _selectedPaymentType = result['paymentType'];
          _startDate = result['startDate'];
          _endDate = result['endDate'];
        });
      }
      _applyFilters();
    }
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
                onPressed: _showFilterDialog,
                icon: Icon(Icons.filter_list, size: 20),
                label: Text('Filter${_selectedPaymentType != null || _startDate != null || _endDate != null ? ' (Active)' : ''}'),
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
        rows: _filteredTransactions.map((txn) {
          return DataRow(
            cells: [
              DataCell(Text(txn.id.substring(0, 8), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                FutureBuilder(
                  future: txn.customerId != null ? _customerService.getById(txn.customerId!) : Future.value(null),
                  builder: (context, snapshot) {
                    if (txn.customerId == null) {
                      return Text('Company Transaction', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppColors.lightTextSecondary,
                      ));
                    }
                    final name = snapshot.data?.name ?? 'Loading...';
                    return Text(name, style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: Future.wait([
                    txn.sellerCompanyId != null ? _companyService.getById(txn.sellerCompanyId!) : Future.value(null),
                    txn.buyerCompanyId != null ? _companyService.getById(txn.buyerCompanyId!) : Future.value(null),
                  ]),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return Text('Loading...', style: Theme.of(context).textTheme.bodyMedium);
                    final seller = snapshot.data![0];
                    final buyer = snapshot.data![1];
                    if (buyer != null) {
                      return Text('${seller?.name ?? 'N/A'} → ${buyer.name}', style: Theme.of(context).textTheme.bodyMedium);
                    } else {
                      return Text(seller?.name ?? 'N/A', style: Theme.of(context).textTheme.bodyMedium);
                    }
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
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TransactionDetailScreen(transactionId: txn.id),
                          ),
                        );
                      },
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
