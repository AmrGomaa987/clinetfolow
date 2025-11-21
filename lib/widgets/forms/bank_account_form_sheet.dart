import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/bank_account.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/services/bank_account_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class BankAccountFormSheet extends StatefulWidget {
  final BankAccount? initial;
  const BankAccountFormSheet({super.key, this.initial});

  @override
  State<BankAccountFormSheet> createState() => _BankAccountFormSheetState();
}

class _BankAccountFormSheetState extends State<BankAccountFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _bankCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();
  String _holderType = 'customer';
  String? _selectedOwnerId;
  bool _loadingOwners = true;
  bool _saving = false;

  final _accountService = BankAccountService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  List<Customer> _customers = [];
  List<Company> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadOwners();
    if (widget.initial != null) {
      final a = widget.initial!;
      _bankCtrl.text = a.bankName;
      _accountCtrl.text = a.accountNumber;
      _holderType = a.accountHolderType;
      _selectedOwnerId = a.customerId ?? a.companyId;
    }
  }

  Future<void> _loadOwners() async {
    setState(() => _loadingOwners = true);
    final customers = await _customerService.getAll();
    final companies = await _companyService.getAll();
    setState(() {
      _customers = customers;
      _companies = companies;
      _loadingOwners = false;
    });
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    _accountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOwnerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select owner')));
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final payload = BankAccount(
        id: widget.initial?.id ?? const Uuid().v4(),
        customerId: _holderType == 'customer' ? _selectedOwnerId : null,
        companyId: _holderType == 'company' ? _selectedOwnerId : null,
        bankName: _bankCtrl.text.trim(),
        accountNumber: _accountCtrl.text.trim(),
        accountHolderType: _holderType,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );

      final ok = widget.initial == null
          ? await _accountService.create(payload) != null
          : await _accountService.update(payload) != null;

      if (mounted) Navigator.pop(context, ok);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save account: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Add Bank Account' : 'Edit Bank Account',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _bankCtrl,
              decoration: const InputDecoration(
                labelText: 'Bank Name',
                prefixIcon: Icon(Icons.account_balance),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Bank name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _accountCtrl,
              decoration: const InputDecoration(
                labelText: 'Account Number',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Account number is required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _holderType,
              decoration: const InputDecoration(
                labelText: 'Holder Type',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'customer', child: Text('Customer')),
                DropdownMenuItem(value: 'company', child: Text('Company')),
              ],
              onChanged: (v) => setState(() {
                _holderType = v ?? 'customer';
                _selectedOwnerId = null;
              }),
            ),
            const SizedBox(height: 12),
            _loadingOwners
                ? const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()))
                : DropdownButtonFormField<String>(
                    value: _selectedOwnerId,
                    decoration: const InputDecoration(
                      labelText: 'Owner',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: _holderType == 'customer'
                        ? _customers
                            .map((c) => DropdownMenuItem<String>(value: c.id, child: Text(c.name)))
                            .toList()
                        : _companies
                            .map((c) => DropdownMenuItem<String>(value: c.id, child: Text(c.name)))
                            .toList(),
                    onChanged: (v) => setState(() => _selectedOwnerId = v),
                    validator: (v) => v == null ? 'Owner required' : null,
                  ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => Navigator.maybePop(context),
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save, color: Colors.white),
                  label: Text(widget.initial == null ? 'Create' : 'Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
