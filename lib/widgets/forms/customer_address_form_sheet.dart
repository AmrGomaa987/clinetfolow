import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/customer_address.dart';
import 'package:clientflow/services/customer_address_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class CustomerAddressFormSheet extends StatefulWidget {
  final String customerId;
  final CustomerAddress? initial;
  const CustomerAddressFormSheet({super.key, required this.customerId, this.initial});

  @override
  State<CustomerAddressFormSheet> createState() => _CustomerAddressFormSheetState();
}

class _CustomerAddressFormSheetState extends State<CustomerAddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _mapCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  bool _saving = false;
  final _service = CustomerAddressService();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      final a = widget.initial!;
      _addressCtrl.text = a.addressText;
      _mapCtrl.text = a.googleMapLink ?? '';
      _latCtrl.text = a.latitude?.toString() ?? '';
      _lngCtrl.text = a.longitude?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _mapCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final payload = CustomerAddress(
        id: widget.initial?.id ?? const Uuid().v4(),
        customerId: widget.customerId,
        addressText: _addressCtrl.text.trim(),
        googleMapLink: _mapCtrl.text.trim().isEmpty ? null : _mapCtrl.text.trim(),
        latitude: double.tryParse(_latCtrl.text.trim()),
        longitude: double.tryParse(_lngCtrl.text.trim()),
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );
      final ok = widget.initial == null
          ? await _service.create(payload) != null
          : await _service.update(payload) != null;
      if (mounted) Navigator.pop(context, ok);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save address: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Add Address' : 'Edit Address',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on_outlined)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mapCtrl,
              decoration: const InputDecoration(labelText: 'Google Maps Link (optional)', prefixIcon: Icon(Icons.link_outlined)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lngCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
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
