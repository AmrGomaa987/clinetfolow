import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/models/bank_account.dart';
import 'package:clientflow/services/bank_account_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/bank_account_form_sheet.dart';
import 'package:intl/intl.dart';

class AccountDetailScreen extends StatefulWidget {
  final String accountId;

  const AccountDetailScreen({super.key, required this.accountId});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  final _accountService = BankAccountService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  
  BankAccount? _account;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    setState(() => _isLoading = true);
    final accounts = await _accountService.getAll();
    final account = accounts.firstWhere(
      (a) => a.id == widget.accountId,
      orElse: () => accounts.isNotEmpty ? accounts.first : throw Exception('Account not found'),
    );
    setState(() {
      _account = account.id == widget.accountId ? account : null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Account Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_account == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Account Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.lightTextSecondary),
              const SizedBox(height: 16),
              Text('Account not found', style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat('MMM dd, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text('${_account!.bankName} Account'),
        actions: [
          IconButton(
            onPressed: () async {
              final changed = await showFormSheet<bool>(
                context,
                BankAccountFormSheet(initial: _account),
              );
              if (changed == true && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account updated')));
                _loadAccount();
              }
            },
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Account',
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
                    Text('Account Information', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 24),
                    _buildInfoRow('Bank Name', _account!.bankName),
                    _buildInfoRow('Account Number', _account!.accountNumber),
                    _buildInfoRow('Account Holder Type', _account!.accountHolderType),
                    _buildInfoRow('Created', dateFormat.format(_account!.createdAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FutureBuilder(
              future: _loadOwner(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Account Owner', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 24),
                          _buildInfoRow('Owner', snapshot.data as String),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _loadOwner() async {
    if (_account!.customerId != null) {
      final customer = await _customerService.getById(_account!.customerId!);
      return customer?.name;
    } else if (_account!.companyId != null) {
      final company = await _companyService.getById(_account!.companyId!);
      return company?.name;
    }
    return null;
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

