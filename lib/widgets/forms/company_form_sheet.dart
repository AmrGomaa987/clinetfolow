import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/services/user_service.dart';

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
  final _userService = UserService();
  List<CRMUser> _users = [];
  String? _managerId;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _descCtrl.text = widget.initial!.description;
      _type = widget.initial!.companyType;
      _managerId = widget.initial!.managerId;
    }
    _loadUsers();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final list = await _userService.getAll();
    if (!mounted) return;
    setState(() => _users = list);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No users found. Create a user first to assign as manager.')));
      return;
    }
    if (_managerId == null || _managerId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Manager is required.')));
      return;
    }
    final manager = await _userService.getById(_managerId!);
    if (manager == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selected manager does not exist. Refresh users or create it.')));
      return;
    }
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
            managerId: _managerId,
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (mounted) {
          if (created != null) {
            Navigator.pop(context, true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create company. Check database/RLS.')));
          }
        }
      } else {
        final updated = await _service.update(
          widget.initial!.copyWith(
            name: _nameCtrl.text.trim(),
            companyType: _type,
            description: _descCtrl.text.trim(),
             managerId: _managerId,
             updatedAt: now,
           ),
         );
        if (mounted) Navigator.pop(context, updated != null);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save company: $e')));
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
            DropdownButtonFormField<String?> (
              value: _managerId?.isEmpty == true ? null : _managerId,
              decoration: const InputDecoration(
                labelText: 'Manager (optional)',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: _users.map((u) => DropdownMenuItem<String?>(
                    value: u.id,
                    child: Text('${u.name} (${u.email})'),
                  )).toList(),
              validator: (v) => (v == null || v.isEmpty) ? 'Manager is required' : null,
              onChanged: (v) => setState(() => _managerId = v),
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
