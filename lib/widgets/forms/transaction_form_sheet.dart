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
  String? _companyId;
  String _paymentType = 'cash';
  DateTime _date = DateTime.now();
  bool _saving = false;

  final _txnService = TransactionService();
  final _itemService = TransactionItemService();
  final _customerService = CustomerService();
  final _companyService = CompanyService();
  List<Customer> _customers = [];
  List<Company> _companies = [];
  final List<_ItemRow> _items = [];

  @override
  void initState() {
    super.initState();
    _loadLookups();
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_date);
    if (widget.initial != null) {
      final t = widget.initial!;
      _customerId = t.customerId;
      _companyId = t.companyId;
      _paymentType = t.paymentType;
      _date = t.transactionDate;
      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_date);
      _depositCtrl.text = t.depositAmount.toString();
      _installmentCtrl.text = t.installmentPerMonth.toString();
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
    if (_customerId == null || _companyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select customer and company')));
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final txnId = widget.initial?.id ?? const Uuid().v4();
      final total = _itemsTotal;
      final txn = CRMTransaction(
        id: txnId,
        customerId: _customerId!,
        companyId: _companyId!,
        branchId: 'default',
        transactionDate: _date,
        paymentType: _paymentType,
        depositAmount: double.tryParse(_depositCtrl.text.trim()) ?? 0,
        installmentPerMonth: double.tryParse(_installmentCtrl.text.trim()) ?? 0,
        totalAmount: total,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );

      final ok = widget.initial == null
          ? await _txnService.create(txn) != null
          : await _txnService.update(txn) != null;

      if (!ok) throw Exception('Could not save transaction');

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save transaction: $e')));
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _companyId,
                    decoration: const InputDecoration(labelText: 'Company', prefixIcon: Icon(Icons.apartment_outlined)),
                    items: _companies
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _companyId = v),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
              ],
            ),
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
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text('Total: ${currency.format(_itemsTotal)}', style: Theme.of(context).textTheme.titleLarge),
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
