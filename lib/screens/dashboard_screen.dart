import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/widgets/kpi_card.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/invoice_service.dart';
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
  double _totalRevenue = 0;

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
    final pendingInvoices = invoices.where((inv) => inv.dueDate.isAfter(now)).length;
    final revenue = transactions.fold<double>(0.0, (sum, txn) => sum + txn.totalAmount);

    setState(() {
      _totalCustomers = customers.length;
      _activeCompanies = companies.length;
      _totalTransactions = transactions.length;
      _pendingInvoices = pendingInvoices;
      _totalRevenue = revenue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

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
                onPressed: () {},
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('New Transaction'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.person_add_outlined, size: 20),
                label: Text('Add Customer'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 48) / 4;
              return Row(
                children: [
                  Expanded(
                    child: KPICard(
                      title: 'Total Customers',
                      value: _totalCustomers.toString(),
                      icon: Icons.people_outline,
                      iconColor: AppColors.royalBlue,
                      subtitle: '+12% from last month',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Active Companies',
                      value: _activeCompanies.toString(),
                      icon: Icons.apartment_outlined,
                      iconColor: AppColors.success,
                      subtitle: '+5% from last month',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Pending Invoices',
                      value: _pendingInvoices.toString(),
                      icon: Icons.description_outlined,
                      iconColor: AppColors.warning,
                      subtitle: '3 overdue',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KPICard(
                      title: 'Total Revenue',
                      value: currencyFormat.format(_totalRevenue),
                      icon: Icons.trending_up,
                      iconColor: AppColors.success,
                      subtitle: '+18% from last month',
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
                              onPressed: () {},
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
                        _buildStatItem('Total Transactions', _totalTransactions.toString(), Icons.receipt_long_outlined, AppColors.royalBlue),
                        const SizedBox(height: 16),
                        _buildStatItem('This Month', '3', Icons.calendar_today_outlined, AppColors.success),
                        const SizedBox(height: 16),
                        _buildStatItem('Avg Transaction', currencyFormat.format(_totalRevenue / (_totalTransactions > 0 ? _totalTransactions : 1)), Icons.show_chart, AppColors.info),
                        const SizedBox(height: 16),
                        _buildStatItem('Payment Methods', '4 Types', Icons.payment_outlined, AppColors.warning),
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
        final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

        return Column(
          children: transactions.map((txn) {
            return FutureBuilder(
              future: _customerService.getById(txn.customerId),
              builder: (context, customerSnapshot) {
                final customerName = customerSnapshot.data?.name ?? 'Loading...';
                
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
                        child: Icon(Icons.receipt, color: AppColors.royalBlue, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customerName,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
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
