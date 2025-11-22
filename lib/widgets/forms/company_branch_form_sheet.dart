import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/company_branch.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/services/user_service.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class CompanyBranchFormSheet extends StatefulWidget {
  final String companyId;
  final CompanyBranch? initial;
  const CompanyBranchFormSheet({super.key, required this.companyId, this.initial});

  @override
  State<CompanyBranchFormSheet> createState() => _CompanyBranchFormSheetState();
}

class _CompanyBranchFormSheetState extends State<CompanyBranchFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String? _representativeId;
  bool _saving = false;
  final _service = CompanyBranchService();
  final _userService = UserService();
  List<CRMUser> _users = [];

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _representativeId = widget.initial!.representativeId;
    }
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final items = await _userService.getAll();
    setState(() => _users = items);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_representativeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select representative')));
      return;
    }
    final rep = await _userService.getById(_representativeId!);
    if (rep == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selected representative not found. Please refresh or create user.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final payload = CompanyBranch(
        id: widget.initial?.id ?? const Uuid().v4(),
        companyId: widget.companyId,
        name: _nameCtrl.text.trim(),
        representativeId: _representativeId!,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );
      final ok = widget.initial == null
          ? await _service.create(payload) != null
          : await _service.update(payload) != null;
      if (mounted) Navigator.pop(context, ok);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save branch: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormSheetScaffold(
      title: widget.initial == null ? 'Create Branch' : 'Edit Branch',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Branch Name', prefixIcon: Icon(Icons.business_outlined)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _representativeId,
              decoration: const InputDecoration(labelText: 'Representative', prefixIcon: Icon(Icons.person_outline)),
              items: _users
                  .map((u) => DropdownMenuItem(value: u.id, child: Text(u.name)))
                  .toList(),
              onChanged: (v) => setState(() => _representativeId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(onPressed: _saving ? null : () => Navigator.maybePop(context), icon: const Icon(Icons.close), label: const Text('Cancel')),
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