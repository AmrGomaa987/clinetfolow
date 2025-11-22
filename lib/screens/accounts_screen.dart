import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/bank_account_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/models/bank_account.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/bank_account_form_sheet.dart';
import 'package:clientflow/screens/account_detail_screen.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final _accountService = BankAccountService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  List<BankAccount> _accounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() => _isLoading = true);
    final accounts = await _accountService.getAll();
    setState(() {
      _accounts = accounts;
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
              Text('Bank Accounts', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(context, const BankAccountFormSheet());
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank account created')));
                    _loadAccounts();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('Add Account'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: _isLoading
                ? Padding(padding: const EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                : _buildAccountTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).brightness == Brightness.dark ? AppColors.darkElevated : AppColors.lightCard,
        ),
        columns: [
          DataColumn(label: Text('Bank Name', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Account Number', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Holder Type', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Owner', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _accounts.map((account) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.royalBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.account_balance, color: AppColors.royalBlue, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(account.bankName, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              DataCell(Text(account.accountNumber, style: Theme.of(context).textTheme.bodyMedium)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: account.accountHolderType == 'company'
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    account.accountHolderType,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: account.accountHolderType == 'company' ? AppColors.success : AppColors.info,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _getOwnerName(account),
                  builder: (context, snapshot) {
                    final name = snapshot.data ?? 'N/A';
                    return Text(name, style: Theme.of(context).textTheme.bodyMedium);
                  },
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
                            builder: (context) => AccountDetailScreen(accountId: account.id),
                          ),
                        );
                      },
                      icon: Icon(Icons.visibility_outlined, size: 20, color: AppColors.royalBlue),
                      tooltip: 'View Details',
                    ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(context, BankAccountFormSheet(initial: account));
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank account updated')));
                          _loadAccounts();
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

  Future<String> _getOwnerName(BankAccount account) async {
    if (account.customerId != null) {
      final customer = await _customerService.getById(account.customerId!);
      return customer?.name ?? 'N/A';
    } else if (account.companyId != null) {
      final company = await _companyService.getById(account.companyId!);
      return company?.name ?? 'N/A';
    }
    return 'N/A';
  }
}
