import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/invoice.dart';
import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class InvoiceFormSheet extends StatefulWidget {
  final Invoice? initial;
  const InvoiceFormSheet({super.key, this.initial});

  @override
  State<InvoiceFormSheet> createState() => _InvoiceFormSheetState();
}

class _InvoiceFormSheetState extends State<InvoiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceNoCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _dueCtrl = TextEditingController();
  String? _transactionId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  bool _saving = false;

  final _invoiceService = InvoiceService();
  final _txnService = TransactionService();
  List<CRMTransaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _dueCtrl.text = DateFormat('yyyy-MM-dd').format(_dueDate);
    if (widget.initial != null) {
      final i = widget.initial!;
      _invoiceNoCtrl.text = i.invoiceNumber;
      _amountCtrl.text = i.totalAmount.toString();
      _transactionId = i.transactionId;
      _dueDate = i.dueDate;
      _dueCtrl.text = DateFormat('yyyy-MM-dd').format(_dueDate);
    }
  }

  Future<void> _loadTransactions() async {
    final txns = await _txnService.getAll();
    setState(() => _transactions = txns);
  }

  Future<void> _pickDue() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
        _dueCtrl.text = DateFormat('yyyy-MM-dd').format(_dueDate);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_transactionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select transaction')));
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final payload = Invoice(
        id: widget.initial?.id ?? const Uuid().v4(),
        transactionId: _transactionId!,
        invoiceNumber: _invoiceNoCtrl.text.trim(),
        totalAmount: double.tryParse(_amountCtrl.text.trim()) ?? 0,
        dueDate: _dueDate,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );

      final ok = widget.initial == null
          ? await _invoiceService.create(payload) != null
          : await _invoiceService.update(payload) != null;

      if (mounted) Navigator.pop(context, ok);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save invoice: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Create Invoice' : 'Edit Invoice',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _invoiceNoCtrl,
              decoration: const InputDecoration(labelText: 'Invoice Number', prefixIcon: Icon(Icons.tag_outlined)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Invoice number required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _transactionId,
              decoration: const InputDecoration(labelText: 'Transaction', prefixIcon: Icon(Icons.receipt_long_outlined)),
              items: _transactions
                  .map((t) => DropdownMenuItem(
                        value: t.id,
                        child: Text('${t.id.substring(0, 8)} • ${DateFormat('MMM dd, yyyy').format(t.transactionDate)}'),
                      ))
                  .toList(),
              onChanged: (v) async {
                setState(() => _transactionId = v);
                final txn = _transactions.firstWhere((e) => e.id == v);
                _amountCtrl.text = txn.totalAmount.toStringAsFixed(0);
              },
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount', prefixIcon: Icon(Icons.attach_money)),
                    validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter amount' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _dueCtrl,
                    readOnly: true,
                    onTap: _pickDue,
                    decoration: const InputDecoration(labelText: 'Due Date', prefixIcon: Icon(Icons.event_outlined)),
                  ),
                ),
              ],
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
