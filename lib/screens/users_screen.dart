import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/user_service.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/user_form_sheet.dart';
import 'package:clientflow/screens/representative_dashboard_screen.dart';
import 'package:intl/intl.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _userService = UserService();
  List<CRMUser> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await _userService.getAll();
    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Users',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(
                    context,
                    const UserFormSheet(),
                  );
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User created')));
                    _loadUsers();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('Add User'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: _isLoading
                ? Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _buildUserTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTable() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkElevated
              : AppColors.lightCard,
        ),
        columns: [
          DataColumn(label: Text('Name', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Email', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Role', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Created', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _users.map((user) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.royalBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          user.name.substring(0, 1).toUpperCase(),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.royalBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(user.name, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              DataCell(Text(user.email, style: Theme.of(context).textTheme.bodyMedium)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    user.role,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.royalBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(Text(dateFormat.format(user.createdAt), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                Row(
                  children: [
                    if (user.role.toLowerCase() == 'representative')
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RepresentativeDashboardScreen(representativeId: user.id),
                            ),
                          );
                        },
                        icon: Icon(Icons.dashboard_outlined, size: 20, color: AppColors.royalBlue),
                        tooltip: 'View Dashboard',
                      ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(
                          context,
                          UserFormSheet(initial: user),
                        );
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User updated')));
                          _loadUsers();
                        }
                      },
                      icon: Icon(Icons.edit_outlined, size: 20, color: AppColors.info),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete User'),
                            content: Text('Are you sure you want to delete ${user.name}? This action cannot be undone.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && mounted) {
                          // Check for constraints first
                          final constraints = await _userService.checkDeletionConstraints(user.id);
                          
                          if (!(constraints['canDelete'] as bool)) {
                            // User is referenced, show detailed error
                            final isManagerOf = constraints['isManagerOf'] as int;
                            final isRepresentativeOf = constraints['isRepresentativeOf'] as int;
                            final companyNames = constraints['companyNames'] as List<String>;
                            final branchNames = constraints['branchNames'] as List<String>;
                            
                            String errorMsg = 'Cannot delete user because they are:\n';
                            if (isManagerOf > 0) {
                              errorMsg += '• Manager of $isManagerOf company(ies): ${companyNames.join(", ")}\n';
                            }
                            if (isRepresentativeOf > 0) {
                              errorMsg += '• Representative of $isRepresentativeOf branch(es): ${branchNames.join(", ")}\n';
                            }
                            errorMsg += '\nPlease reassign these before deleting.';
                            
                            if (mounted) {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Cannot Delete User'),
                                  content: Text(errorMsg),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return;
                          }
                          
                          // User can be deleted, proceed
                          try {
                            // Optimistically remove from UI first
                            setState(() {
                              _users.removeWhere((u) => u.id == user.id);
                            });
                            
                            // Then delete from database
                            await _userService.delete(user.id);
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('User deleted successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              // Reload to ensure consistency
                              _loadUsers();
                            }
                          } catch (e) {
                            // If delete failed, restore the user in the list
                            if (mounted) {
                              setState(() {
                                _users.add(user);
                                _users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to delete user: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }
                      },
                      icon: Icon(Icons.delete_outlined, size: 20, color: Colors.red),
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

