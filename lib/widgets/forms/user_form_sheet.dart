import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/services/user_service.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/user_company_service.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';

class UserFormSheet extends StatefulWidget {
  final CRMUser? initial;
  const UserFormSheet({super.key, this.initial});

  @override
  State<UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<UserFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'Admin';
  List<String> _selectedCompanyIds = [];
  bool _saving = false;
  bool _loading = true;
  final _userService = UserService();
  final _companyService = CompanyService();
  final _userCompanyService = UserCompanyService();
  List<Company> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    
    // Load companies
    final companies = await _companyService.getAll();
    
    // Load existing user data if editing
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _emailCtrl.text = widget.initial!.email;
      _role = widget.initial!.role;
      
      // Load user's companies
      final companyIds = await _userCompanyService.getCompanyIdsByUserId(widget.initial!.id);
      _selectedCompanyIds = companyIds;
    }
    
    setState(() {
      _companies = companies;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final user = CRMUser(
        id: widget.initial?.id ?? const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        role: _role,
        createdAt: widget.initial?.createdAt ?? now,
        updatedAt: now,
      );
      
      final saved = widget.initial == null
          ? await _userService.create(user)
          : await _userService.update(user);
      
      if (saved != null) {
        // Update user-company relationships
        await _userCompanyService.setUserCompanies(saved.id, _selectedCompanyIds);
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save user')));
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save user: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return FormSheetScaffold(
        title: widget.initial == null ? 'Add User' : 'Edit User',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return FormSheetScaffold(
      title: widget.initial == null ? 'Add User' : 'Edit User',
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Invalid email format';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                  DropdownMenuItem(value: 'Employee', child: Text('Employee')),
                  DropdownMenuItem(value: 'Representative', child: Text('Representative')),
                ],
                onChanged: (v) => setState(() => _role = v ?? 'Admin'),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.business_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Companies (Optional)',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_companies.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'No companies available',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    else
                      ..._companies.map((company) => CheckboxListTile(
                            title: Text(company.name),
                            subtitle: Text(company.companyType),
                            value: _selectedCompanyIds.contains(company.id),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selectedCompanyIds.add(company.id);
                                } else {
                                  _selectedCompanyIds.remove(company.id);
                                }
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          )),
                  ],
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

