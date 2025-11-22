import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/widgets/kpi_card.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/screens/transactions_screen.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/transaction_form_sheet.dart';
import 'package:clientflow/widgets/forms/customer_form_sheet.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  final _transactionService = TransactionService();
  final _invoiceService = InvoiceService();

  int _totalCustomers = 0;
  int _activeCompanies = 0;
  int _totalTransactions = 0;
  int _pendingInvoices = 0;
  int _overdueInvoices = 0;
  double _totalRevenue = 0;
  int _transactionsThisMonth = 0;
  int _customersLastMonth = 0;
  int _companiesLastMonth = 0;
  double _revenueLastMonth = 0.0;
  Set<String> _paymentMethods = {};

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final customers = await _customerService.getAll();
    final companies = await _companyService.getAll();
    final transactions = await _transactionService.getAll();
    final invoices = await _invoiceService.getAll();

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfLastMonth = DateTime(now.year, now.month - 1, 1);

    // Calculate pending invoices (unpaid and not overdue)
    final pendingInvoices = invoices
        .where((inv) => inv.status == 'unpaid' && inv.dueDate.isAfter(now))
        .length;

    // Calculate overdue invoices
    final overdueInvoices = invoices
        .where((inv) =>
            inv.status == 'overdue' ||
            (!inv.isPaid && inv.dueDate.isBefore(now)))
        .length;

    // Calculate revenue
    final revenue =
        transactions.fold<double>(0.0, (sum, txn) => sum + txn.totalAmount);

    // Transactions this month
    final transactionsThisMonth = transactions
        .where((txn) =>
            txn.transactionDate.isAfter(startOfMonth) ||
            txn.transactionDate.isAtSameMomentAs(startOfMonth))
        .length;

    // Customers last month
    final customersLastMonth = customers
        .where((c) =>
            c.createdAt.isBefore(startOfMonth) &&
            c.createdAt
                .isAfter(startOfLastMonth.subtract(const Duration(days: 1))))
        .length;

    // Companies last month
    final companiesLastMonth = companies
        .where((c) =>
            c.createdAt.isBefore(startOfMonth) &&
            c.createdAt
                .isAfter(startOfLastMonth.subtract(const Duration(days: 1))))
        .length;

    // Revenue last month
    final revenueLastMonth = transactions
        .where((txn) =>
            txn.transactionDate.isBefore(startOfMonth) &&
            txn.transactionDate
                .isAfter(startOfLastMonth.subtract(const Duration(days: 1))))
        .fold<double>(0.0, (sum, txn) => sum + txn.totalAmount);

    // Payment methods
    final paymentMethods = transactions.map((txn) => txn.paymentType).toSet();

    setState(() {
      _totalCustomers = customers.length;
      _activeCompanies = companies.length;
      _totalTransactions = transactions.length;
      _pendingInvoices = pendingInvoices;
      _overdueInvoices = overdueInvoices;
      _totalRevenue = revenue;
      _transactionsThisMonth = transactionsThisMonth;
      _customersLastMonth = customersLastMonth;
      _companiesLastMonth = companiesLastMonth;
      _revenueLastMonth = revenueLastMonth;
      _paymentMethods = paymentMethods;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat =
        NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Welcome back!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(
                      context, const TransactionFormSheet());
                  if (changed == true && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaction created')));
                    _loadDashboardData();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('New Transaction'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(
                      context, const CustomerFormSheet());
                  if (changed == true && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Customer created')));
                    _loadDashboardData();
                  }
                },
                icon: Icon(Icons.person_add_outlined, size: 20),
                label: Text('Add Customer'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                children: [
                  Expanded(
                    child: KPICard(
                      title: 'Total Customers',
                      value: _totalCustomers.toString(),
                      icon: Icons.people_outline,
                      iconColor: AppColors.royalBlue,
                      subtitle: _getCustomerChangeText(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Active Companies',
                      value: _activeCompanies.toString(),
                      icon: Icons.apartment_outlined,
                      iconColor: AppColors.success,
                      subtitle: _getCompanyChangeText(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Pending Invoices',
                      value: _pendingInvoices.toString(),
                      icon: Icons.description_outlined,
                      iconColor: AppColors.warning,
                      subtitle: _overdueInvoices > 0
                          ? '$_overdueInvoices overdue'
                          : 'All up to date',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Total Revenue',
                      value: currencyFormat.format(_totalRevenue),
                      icon: Icons.trending_up,
                      iconColor: AppColors.success,
                      subtitle: _getRevenueChangeText(),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Recent Transactions',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const TransactionsScreen()),
                                );
                              },
                              child: Text('View All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildRecentTransactionsList(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transaction Stats',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        _buildStatItem(
                            'Total Transactions',
                            _totalTransactions.toString(),
                            Icons.receipt_long_outlined,
                            AppColors.royalBlue),
                        const SizedBox(height: 16),
                        _buildStatItem(
                            'This Month',
                            _transactionsThisMonth.toString(),
                            Icons.calendar_today_outlined,
                            AppColors.success),
                        const SizedBox(height: 16),
                        _buildStatItem(
                            'Avg Transaction',
                            currencyFormat.format(_totalRevenue /
                                (_totalTransactions > 0
                                    ? _totalTransactions
                                    : 1)),
                            Icons.show_chart,
                            AppColors.info),
                        const SizedBox(height: 16),
                        _buildStatItem(
                            'Payment Methods',
                            '${_paymentMethods.length} Types',
                            Icons.payment_outlined,
                            AppColors.warning),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsList() {
    return FutureBuilder(
      future: _transactionService.getAll(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        final transactions = snapshot.data!.take(5).toList();
        final dateFormat = DateFormat('MMM dd, yyyy');
        final currencyFormat =
            NumberFormat.currency(symbol: '\$', decimalDigits: 0);

        return Column(
          children: transactions.map((txn) {
            return FutureBuilder(
              future: _getTransactionParticipant(txn),
              builder: (context, snapshot) {
                final participantName = snapshot.data ?? 'Loading...';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.royalBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.receipt,
                            color: AppColors.royalBlue, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              participantName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(txn.transactionDate),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            currencyFormat.format(txn.totalAmount),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getPaymentTypeColor(txn.paymentType)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              txn.paymentType,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color:
                                        _getPaymentTypeColor(txn.paymentType),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<String> _getTransactionParticipant(CRMTransaction txn) async {
    if (txn.customerId != null) {
      final customer = await _customerService.getById(txn.customerId!);
      return customer?.name ?? 'Unknown Customer';
    } else if (txn.buyerCompanyId != null && txn.sellerCompanyId != null) {
      final seller = await _companyService.getById(txn.sellerCompanyId!);
      final buyer = await _companyService.getById(txn.buyerCompanyId!);
      return '${seller?.name ?? 'Unknown'} → ${buyer?.name ?? 'Unknown'}';
    } else if (txn.sellerCompanyId != null) {
      final seller = await _companyService.getById(txn.sellerCompanyId!);
      return seller?.name ?? 'Unknown Company';
    }
    return 'Unknown';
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

  String _getCustomerChangeText() {
    if (_customersLastMonth == 0) {
      return _totalCustomers > 0 ? 'New this month' : 'No customers yet';
    }
    final change = _totalCustomers - _customersLastMonth;
    final percent = ((change / _customersLastMonth) * 100).toStringAsFixed(0);
    if (change > 0) {
      return '+$percent% from last month';
    } else if (change < 0) {
      return '$percent% from last month';
    } else {
      return 'No change from last month';
    }
  }

  String _getCompanyChangeText() {
    if (_companiesLastMonth == 0) {
      return _activeCompanies > 0 ? 'New this month' : 'No companies yet';
    }
    final change = _activeCompanies - _companiesLastMonth;
    final percent = ((change / _companiesLastMonth) * 100).toStringAsFixed(0);
    if (change > 0) {
      return '+$percent% from last month';
    } else if (change < 0) {
      return '$percent% from last month';
    } else {
      return 'No change from last month';
    }
  }

  String _getRevenueChangeText() {
    if (_revenueLastMonth == 0) {
      return _totalRevenue > 0 ? 'New this month' : 'No revenue yet';
    }
    final change = _totalRevenue - _revenueLastMonth;
    final percent = ((change / _revenueLastMonth) * 100).toStringAsFixed(0);
    if (change > 0) {
      return '+$percent% from last month';
    } else if (change < 0) {
      return '$percent% from last month';
    } else {
      return 'No change from last month';
    }
  }
}
