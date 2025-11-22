import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/models/transaction_item.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/transaction_item_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/services/user_service.dart';
import 'package:clientflow/models/company_branch.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class TransactionFormSheet extends StatefulWidget {
  final CRMTransaction? initial;
  const TransactionFormSheet({super.key, this.initial});

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _depositCtrl = TextEditingController(text: '0');
  final _installmentCtrl = TextEditingController(text: '0');
  String? _customerId;
  String? _sellerCompanyId;
  String? _buyerCompanyId;
  String? _sellerBranchId;
  String? _buyerBranchId;
  String _transactionType = 'company_to_company'; // 'customer_to_company' or 'company_to_company'
  String _paymentType = 'cash';
  DateTime _date = DateTime.now();
  bool _saving = false;

  final _txnService = TransactionService();
  final _itemService = TransactionItemService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  final _branchService = CompanyBranchService();
  final _userService = UserService();
  List<Customer> _customers = [];
  List<Company> _companies = [];
  List<CompanyBranch> _sellerBranches = [];
  List<CompanyBranch> _buyerBranches = [];
  final List<_ItemRow> _items = [];

  @override
  void initState() {
    super.initState();
    _loadLookups();
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_date);
    if (widget.initial != null) {
      final t = widget.initial!;
      _customerId = t.customerId;
      _sellerCompanyId = t.sellerCompanyId;
      _buyerCompanyId = t.buyerCompanyId;
      _sellerBranchId = t.branchId; // Legacy: branch was seller branch
      _transactionType = t.buyerCompanyId != null ? 'company_to_company' : 'customer_to_company';
      _paymentType = t.paymentType;
      _date = t.transactionDate;
      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_date);
      _depositCtrl.text = t.depositAmount.toString();
      _installmentCtrl.text = t.installmentPerMonth.toString();
      // Load branches for both companies
      if (_sellerCompanyId != null) {
        _loadSellerBranches(_sellerCompanyId);
      }
      if (_buyerCompanyId != null) {
        _loadBuyerBranches(_buyerCompanyId);
      }
      // Items are not preloaded here to keep it simple
    }
  }

  Future<void> _loadLookups() async {
    final customers = await _customerService.getAll();
    final companies = await _companyService.getAll();
    setState(() {
      _customers = customers;
      _companies = companies;
    });
  }

  Future<void> _loadSellerBranches(String? companyId) async {
    if (companyId == null) {
      setState(() => _sellerBranches = []);
      return;
    }
    final branches = await _branchService.getByCompanyId(companyId);
    setState(() {
      _sellerBranches = branches;
      // Reset branch selection if current branch is not in the list
      if (_sellerBranchId != null && !branches.any((b) => b.id == _sellerBranchId)) {
        _sellerBranchId = null;
      }
    });
  }

  Future<void> _loadBuyerBranches(String? companyId) async {
    if (companyId == null) {
      setState(() => _buyerBranches = []);
      return;
    }
    final branches = await _branchService.getByCompanyId(companyId);
    setState(() {
      _buyerBranches = branches;
      // Reset branch selection if current branch is not in the list
      if (_buyerBranchId != null && !branches.any((b) => b.id == _buyerBranchId)) {
        _buyerBranchId = null;
      }
    });
  }

  double get _itemsTotal => _items.fold(0.0, (s, e) => s + e.total);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_date);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Validate transaction type and participants
    if (_transactionType == 'customer_to_company') {
      if (_customerId == null || _sellerCompanyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select customer and supplier company')));
        return;
      }
      // Validate seller company is Supplier
      final sellerCompany = _companies.where((c) => c.id == _sellerCompanyId).firstOrNull;
      if (sellerCompany == null || sellerCompany.companyType != 'Supplier') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller company must be a Supplier company')));
        return;
      }
    } else {
      if (_sellerCompanyId == null || _buyerCompanyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select supplier and buyer companies')));
        return;
      }
      if (_sellerCompanyId == _buyerCompanyId) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supplier and buyer companies must be different')));
        return;
      }
      // Validate seller company is Supplier
      final sellerCompany = _companies.where((c) => c.id == _sellerCompanyId).firstOrNull;
      if (sellerCompany == null || sellerCompany.companyType != 'Supplier') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller company must be a Supplier company')));
        return;
      }
    }
    
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }
    
    // Validate sellerCompanyId is not null (should never happen after validation above)
    if (_sellerCompanyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller company is required')));
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final txnId = widget.initial?.id ?? const Uuid().v4();
      final total = _itemsTotal;
      // Use seller branch for backward compatibility (or we could add buyer_branch_id field later)
      final txn = CRMTransaction(
        id: txnId,
        customerId: _transactionType == 'customer_to_company' ? _customerId : null,
        sellerCompanyId: _sellerCompanyId!,
        buyerCompanyId: _transactionType == 'company_to_company' ? _buyerCompanyId : null,
        branchId: _sellerBranchId, // Seller branch (optional)
        transactionDate: _date,
        paymentType: _paymentType,
        depositAmount: double.tryParse(_depositCtrl.text.trim()) ?? 0,
        installmentPerMonth: double.tryParse(_installmentCtrl.text.trim()) ?? 0,
        totalAmount: total,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );

      CRMTransaction? savedTxn;
      try {
        savedTxn = widget.initial == null
            ? await _txnService.create(txn)
            : await _txnService.update(txn);
      } catch (e) {
        // Re-throw with more context
        final errorMsg = e.toString();
        print('Transaction save error details: $errorMsg');
        throw Exception('Failed to save transaction: $errorMsg');
      }

      if (savedTxn == null) {
        throw Exception('Transaction could not be saved. Please verify all fields are correct.');
      }

      // Create items sequentially
      for (final e in _items) {
        final item = TransactionItem(
          id: const Uuid().v4(),
          transactionId: txnId,
          itemName: e.name.text.trim(),
          quantity: int.tryParse(e.qty.text.trim()) ?? 1,
          unitType: e.unit.text.trim().isEmpty ? 'unit' : e.unit.text.trim(),
          pricePerItem: double.tryParse(e.price.text.trim()) ?? 0,
          totalPrice: (int.tryParse(e.qty.text.trim()) ?? 1) * (double.tryParse(e.price.text.trim()) ?? 0),
          createdAt: now,
          updatedAt: now,
        );
        await _itemService.create(item);
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save transaction: $errorMessage'),
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.red,
        ),
      );
      print('Full error: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addItemRow() {
    setState(() {
      _items.add(_ItemRow());
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    return FormSheetScaffold(
      title: widget.initial == null ? 'New Transaction' : 'Edit Transaction',
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            DropdownButtonFormField<String>(
              value: _transactionType,
              decoration: const InputDecoration(labelText: 'Transaction Type', prefixIcon: Icon(Icons.swap_horiz)),
              items: const [
                DropdownMenuItem(value: 'company_to_company', child: Text('Company to Company')),
                DropdownMenuItem(value: 'customer_to_company', child: Text('Customer to Company')),
              ],
              onChanged: (v) {
                setState(() {
                  _transactionType = v ?? 'company_to_company';
                  _customerId = null;
                  _buyerCompanyId = null;
                });
              },
            ),
            const SizedBox(height: 12),
            if (_transactionType == 'customer_to_company') ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _customerId,
                      decoration: const InputDecoration(labelText: 'Customer', prefixIcon: Icon(Icons.people_outline)),
                      items: _customers
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _customerId = v),
                      validator: (v) => _transactionType == 'customer_to_company' && v == null ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sellerCompanyId,
                      decoration: const InputDecoration(labelText: 'Supplier Company', prefixIcon: Icon(Icons.apartment_outlined)),
                      items: _companies
                          .where((c) => c.companyType == 'Supplier')
                          .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (Supplier)')))
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          _sellerCompanyId = v;
                          _sellerBranchId = null;
                        });
                        if (v != null) {
                          _loadSellerBranches(v);
                        }
                      },
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Display seller company representative
              if (_sellerCompanyId != null)
                FutureBuilder<Company?>(
                  future: _companyService.getById(_sellerCompanyId!),
                  builder: (context, snapshot) {
                    final company = snapshot.data;
                    if (company?.managerId == null) return const SizedBox.shrink();
                    return FutureBuilder<CRMUser?>(
                      future: _userService.getById(company!.managerId!),
                      builder: (context, userSnap) {
                        final manager = userSnap.data;
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.royalBlue.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person_outline, size: 16, color: AppColors.royalBlue),
                              const SizedBox(width: 8),
                              Text(
                                'Supplier Representative: ${manager?.name ?? 'Loading...'}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.royalBlue,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              const SizedBox(height: 12),
              // Seller branch (optional)
              DropdownButtonFormField<String>(
                value: _sellerBranchId,
                decoration: const InputDecoration(labelText: 'Supplier Branch (Optional)', prefixIcon: Icon(Icons.business_outlined)),
                items: _sellerBranches
                    .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
                    .toList(),
                onChanged: (v) => setState(() => _sellerBranchId = v),
                hint: _sellerCompanyId == null 
                    ? const Text('Select supplier company first')
                    : _sellerBranches.isEmpty 
                        ? const Text('No branches available (optional)')
                        : const Text('Select branch (optional)'),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sellerCompanyId,
                      decoration: const InputDecoration(labelText: 'Supplier Company', prefixIcon: Icon(Icons.store_outlined)),
                      items: _companies
                          .where((c) => c.companyType == 'Supplier')
                          .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (Supplier)')))
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          _sellerCompanyId = v;
                          _sellerBranchId = null;
                        });
                        if (v != null) {
                          _loadSellerBranches(v);
                        }
                      },
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _buyerCompanyId,
                      decoration: const InputDecoration(labelText: 'Buyer Company', prefixIcon: Icon(Icons.shopping_cart_outlined)),
                      items: _companies
                          .where((c) => c.id != _sellerCompanyId && c.companyType == 'Buyer')
                          .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (Buyer)')))
                          .toList(),
                      onChanged: (v) {
                        setState(() => _buyerCompanyId = v);
                        if (v != null) {
                          _loadBuyerBranches(v);
                        }
                      },
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Display representatives
              Row(
                children: [
                  Expanded(
                    child: _sellerCompanyId != null
                        ? FutureBuilder<Company?>(
                            future: _companyService.getById(_sellerCompanyId!),
                            builder: (context, snapshot) {
                              final company = snapshot.data;
                              if (company?.managerId == null) return const SizedBox.shrink();
                              return FutureBuilder<CRMUser?>(
                                future: _userService.getById(company!.managerId!),
                                builder: (context, userSnap) {
                                  final manager = userSnap.data;
                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.royalBlue.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.person_outline, size: 14, color: AppColors.royalBlue),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            'Supplier: ${manager?.name ?? 'Loading...'}',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.royalBlue,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buyerCompanyId != null
                        ? FutureBuilder<Company?>(
                            future: _companyService.getById(_buyerCompanyId!),
                            builder: (context, snapshot) {
                              final company = snapshot.data;
                              if (company?.managerId == null) return const SizedBox.shrink();
                              return FutureBuilder<CRMUser?>(
                                future: _userService.getById(company!.managerId!),
                                builder: (context, userSnap) {
                                  final manager = userSnap.data;
                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.person_outline, size: 14, color: AppColors.success),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            'Buyer: ${manager?.name ?? 'Loading...'}',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.success,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Seller branch (optional)
              DropdownButtonFormField<String>(
                value: _sellerBranchId,
                decoration: const InputDecoration(labelText: 'Supplier Branch (Optional)', prefixIcon: Icon(Icons.business_outlined)),
                items: _sellerBranches
                    .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
                    .toList(),
                onChanged: (v) => setState(() => _sellerBranchId = v),
                hint: _sellerCompanyId == null 
                    ? const Text('Select supplier company first')
                    : _sellerBranches.isEmpty 
                        ? const Text('No branches available (optional)')
                        : const Text('Select branch (optional)'),
              ),
              const SizedBox(height: 12),
              // Buyer branch (optional)
              DropdownButtonFormField<String>(
                value: _buyerBranchId,
                decoration: const InputDecoration(labelText: 'Buyer Branch (Optional)', prefixIcon: Icon(Icons.business_outlined)),
                items: _buyerBranches
                    .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
                    .toList(),
                onChanged: (v) => setState(() => _buyerBranchId = v),
                hint: _buyerCompanyId == null 
                    ? const Text('Select buyer company first')
                    : _buyerBranches.isEmpty 
                        ? const Text('No branches available (optional)')
                        : const Text('Select branch (optional)'),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dateCtrl,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: const InputDecoration(labelText: 'Transaction Date', prefixIcon: Icon(Icons.calendar_today_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _paymentType,
                    decoration: const InputDecoration(labelText: 'Payment Type', prefixIcon: Icon(Icons.payment_outlined)),
                    items: const [
                      DropdownMenuItem(value: 'cash', child: Text('Cash')),
                      DropdownMenuItem(value: 'installment', child: Text('Installment')),
                      DropdownMenuItem(value: 'advance', child: Text('Advance')),
                      DropdownMenuItem(value: 'mixed', child: Text('Mixed')),
                    ],
                    onChanged: (v) => setState(() => _paymentType = v ?? 'cash'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Deposit Amount', prefixIcon: Icon(Icons.savings_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _installmentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Installment / month', prefixIcon: Icon(Icons.schedule_outlined)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Items', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton.icon(onPressed: _addItemRow, icon: const Icon(Icons.add), label: const Text('Add Item')),
              ],
            ),
            const SizedBox(height: 8),
            ..._items.map((row) => _ItemEditor(
                  row: row,
                  onRemove: () {
                    setState(() => _items.remove(row));
                  },
                  onChanged: () => setState(() {}),
                )),
            if (_items.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.royalBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildCalculationRow(context, 'Items Subtotal:', currency.format(_itemsTotal)),
                    const SizedBox(height: 8),
                    _buildCalculationRow(context, 'Deposit Amount:', currency.format(double.tryParse(_depositCtrl.text.trim()) ?? 0)),
                    const SizedBox(height: 8),
                    _buildCalculationRow(context, 'Installment/Month:', currency.format(double.tryParse(_installmentCtrl.text.trim()) ?? 0)),
                    const Divider(height: 24),
                    _buildCalculationRow(
                      context, 
                      'Total Amount:', 
                      currency.format(_itemsTotal),
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ],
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
      ),
    );
  }

  Widget _buildCalculationRow(BuildContext context, String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? AppColors.royalBlue : null,
          ),
        ),
      ],
    );
  }
}

class _ItemRow {
  final TextEditingController name = TextEditingController();
  final TextEditingController qty = TextEditingController(text: '1');
  final TextEditingController unit = TextEditingController(text: 'unit');
  final TextEditingController price = TextEditingController(text: '0');
  double get total => (int.tryParse(qty.text) ?? 1) * (double.tryParse(price.text) ?? 0);
}

class _ItemEditor extends StatelessWidget {
  final _ItemRow row;
  final VoidCallback onRemove;
  final VoidCallback onChanged;
  const _ItemEditor({required this.row, required this.onRemove, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: row.name,
              decoration: const InputDecoration(labelText: 'Item name', prefixIcon: Icon(Icons.inventory_2_outlined)),
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: row.qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Qty'),
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: row.unit,
              decoration: const InputDecoration(labelText: 'Unit'),
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: row.price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
              onChanged: (_) => onChanged(),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: Text(
              NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(row.total),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
        ],
      ),
    );
  }
}
