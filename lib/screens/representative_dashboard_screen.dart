import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/models/company_branch.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/models/company.dart';
import 'package:intl/intl.dart';

class RepresentativeDashboardScreen extends StatefulWidget {
  final String representativeId;
  const RepresentativeDashboardScreen({super.key, required this.representativeId});

  @override
  State<RepresentativeDashboardScreen> createState() => _RepresentativeDashboardScreenState();
}

class _RepresentativeDashboardScreenState extends State<RepresentativeDashboardScreen> {
  final _branchService = CompanyBranchService();
  final _transactionService = TransactionService();
  final _companyService = CompanyService();
  List<CompanyBranch> _branches = [];
  List<CRMTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    // Get all branches for this representative
    final allBranches = await _branchService.getAll();
    _branches = allBranches.where((b) => b.representativeId == widget.representativeId).toList();
    
    // Get all transactions for branches this representative manages
    final allTransactions = await _transactionService.getAll();
    final branchIds = _branches.map((b) => b.id).toSet();
    _transactions = allTransactions.where((t) => t.branchId != null && branchIds.contains(t.branchId)).toList();
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    final totalAmount = _transactions.fold<double>(0.0, (sum, t) => sum + t.totalAmount);
    final transactionCount = _transactions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Work Dashboard'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.business_outlined, color: AppColors.royalBlue),
                                    const SizedBox(width: 8),
                                    Text('Branches', style: Theme.of(context).textTheme.titleSmall),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _branches.length.toString(),
                                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: AppColors.royalBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.receipt_long_outlined, color: AppColors.success),
                                    const SizedBox(width: 8),
                                    Text('Transactions', style: Theme.of(context).textTheme.titleSmall),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  transactionCount.toString(),
                                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.attach_money_outlined, color: AppColors.warning),
                                    const SizedBox(width: 8),
                                    Text('Total Amount', style: Theme.of(context).textTheme.titleSmall),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  currencyFormat.format(totalAmount),
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Branches Section
                  Text('My Branches', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  if (_branches.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.business_outlined, size: 64, color: AppColors.lightTextSecondary),
                              const SizedBox(height: 16),
                              Text('No branches assigned', style: Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ..._branches.map((branch) => FutureBuilder<Company?>(
                      future: _companyService.getById(branch.companyId),
                      builder: (context, snapshot) {
                        final company = snapshot.data;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: ListTile(
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.royalBlue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.business_outlined, color: AppColors.royalBlue),
                              ),
                              title: Text(branch.name, style: Theme.of(context).textTheme.titleMedium),
                              subtitle: Text(
                                company?.name ?? 'Loading...',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              trailing: Icon(Icons.chevron_right, color: AppColors.lightTextSecondary),
                            ),
                          ),
                        );
                      },
                    )),
                  
                  const SizedBox(height: 24),
                  
                  // Transactions Section
                  Row(
                    children: [
                      Text('My Transactions', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      Text(
                        '${_transactions.length} transactions',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_transactions.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.lightTextSecondary),
                              const SizedBox(height: 16),
                              Text('No transactions yet', style: Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ..._transactions.map((txn) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _getPaymentTypeColor(txn.paymentType).withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          txn.paymentType.toUpperCase(),
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: _getPaymentTypeColor(txn.paymentType),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        currencyFormat.format(txn.totalAmount),
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  FutureBuilder<Company?>(
                                    future: _companyService.getById(txn.sellerCompanyId ?? ''),
                                    builder: (context, snapshot) {
                                      final seller = snapshot.data;
                                      return Row(
                                        children: [
                                          Icon(Icons.store_outlined, size: 16, color: AppColors.lightTextSecondary),
                                          const SizedBox(width: 4),
                                          Text('Seller: ${seller?.name ?? 'Loading...'}', style: Theme.of(context).textTheme.bodySmall),
                                        ],
                                      );
                                    },
                                  ),
                                  if (txn.buyerCompanyId != null) ...[
                                    const SizedBox(height: 4),
                                    FutureBuilder<Company?>(
                                      future: _companyService.getById(txn.buyerCompanyId!),
                                      builder: (context, snapshot) {
                                        final buyer = snapshot.data;
                                        return Row(
                                          children: [
                                            Icon(Icons.shopping_cart_outlined, size: 16, color: AppColors.lightTextSecondary),
                                            const SizedBox(width: 4),
                                            Text('Buyer: ${buyer?.name ?? 'Loading...'}', style: Theme.of(context).textTheme.bodySmall),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.lightTextSecondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        dateFormat.format(txn.transactionDate),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                ],
              ),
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

