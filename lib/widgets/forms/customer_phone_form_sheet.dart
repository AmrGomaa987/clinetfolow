import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/customer_phone.dart';
import 'package:clientflow/services/customer_phone_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class CustomerPhoneFormSheet extends StatefulWidget {
  final String customerId;
  final CustomerPhone? initial;
  const CustomerPhoneFormSheet({super.key, required this.customerId, this.initial});

  @override
  State<CustomerPhoneFormSheet> createState() => _CustomerPhoneFormSheetState();
}

class _CustomerPhoneFormSheetState extends State<CustomerPhoneFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  String _type = 'mobile';
  bool _saving = false;
  final _service = CustomerPhoneService();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _phoneCtrl.text = widget.initial!.phoneNumber;
      _type = widget.initial!.phoneType;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final payload = CustomerPhone(
        id: widget.initial?.id ?? const Uuid().v4(),
        customerId: widget.customerId,
        phoneNumber: _phoneCtrl.text.trim(),
        phoneType: _type,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );
      final ok = widget.initial == null
          ? await _service.create(payload) != null
          : await _service.update(payload) != null;
      if (mounted) Navigator.pop(context, ok);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save phone: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Add Phone' : 'Edit Phone',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'mobile', child: Text('Mobile')),
                DropdownMenuItem(value: 'home', child: Text('Home')),
                DropdownMenuItem(value: 'work', child: Text('Work')),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'mobile'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(onPressed: _saving ? null : () => Navigator.maybePop(context), icon: const Icon(Icons.close), label: const Text('Cancel')),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving ? const SizedBox(width:16, height:16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save, color: Colors.white),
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
