import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class CustomerFormSheet extends StatefulWidget {
  final Customer? initial;

  const CustomerFormSheet({super.key, this.initial});

  @override
  State<CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends State<CustomerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  bool _saving = false;
  final _service = CustomerService();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      if (widget.initial == null) {
        final created = await _service.create(
          Customer(
            id: const Uuid().v4(),
            name: _nameCtrl.text.trim(),
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (mounted) Navigator.pop(context, created != null);
      } else {
        final updated = await _service.update(
          widget.initial!.copyWith(
            name: _nameCtrl.text.trim(),
            updatedAt: now,
          ),
        );
        if (mounted) Navigator.pop(context, updated != null);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save customer: $e')), 
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Add Customer' : 'Edit Customer',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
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
            )
          ],
        ),
      ),
    );
  }
}
