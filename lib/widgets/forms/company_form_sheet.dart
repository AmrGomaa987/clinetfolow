import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class CompanyFormSheet extends StatefulWidget {
  final Company? initial;
  const CompanyFormSheet({super.key, this.initial});

  @override
  State<CompanyFormSheet> createState() => _CompanyFormSheetState();
}

class _CompanyFormSheetState extends State<CompanyFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _type = 'Supplier';
  bool _saving = false;
  final _service = CompanyService();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _descCtrl.text = widget.initial!.description;
      _type = widget.initial!.companyType;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      if (widget.initial == null) {
        final created = await _service.create(
          Company(
            id: const Uuid().v4(),
            name: _nameCtrl.text.trim(),
            companyType: _type,
            description: _descCtrl.text.trim(),
            managerId: 'unassigned',
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (mounted) Navigator.pop(context, created != null);
      } else {
        final updated = await _service.update(
          widget.initial!.copyWith(
            name: _nameCtrl.text.trim(),
            companyType: _type,
            description: _descCtrl.text.trim(),
            updatedAt: now,
          ),
        );
        if (mounted) Navigator.pop(context, updated != null);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save company: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Add Company' : 'Edit Company',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Company Name',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Company Type',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Supplier', child: Text('Supplier')),
                DropdownMenuItem(value: 'Buyer', child: Text('Buyer')),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'Supplier'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
              ),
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
