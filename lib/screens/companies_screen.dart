import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/models/company.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/company_form_sheet.dart';
import 'package:clientflow/screens/company_detail_screen.dart';

class CompaniesScreen extends StatefulWidget {
  const CompaniesScreen({super.key});

  @override
  State<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends State<CompaniesScreen> {
  final _companyService = CompanyService();
  final _branchService = CompanyBranchService();
  List<Company> _companies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    setState(() => _isLoading = true);
    final companies = await _companyService.getAll();
    setState(() {
      _companies = companies;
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
              Text('Companies', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(context, const CompanyFormSheet());
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Company created')));
                    _loadCompanies();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('Add Company'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: _isLoading
                ? Padding(padding: const EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                : _buildCompanyTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyTable() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).brightness == Brightness.dark ? AppColors.darkElevated : AppColors.lightCard,
        ),
        columns: [
          DataColumn(label: Text('Company Name', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Type', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Branches', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Description', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Created Date', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _companies.map((company) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.apartment, color: AppColors.success, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(company.name, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: company.companyType == 'Supplier'
                        ? AppColors.royalBlue.withValues(alpha: 0.1)
                        : AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    company.companyType,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: company.companyType == 'Supplier' ? AppColors.royalBlue : AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _branchService.getByCompanyId(company.id),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.length ?? 0;
                    return Text(count.toString(), style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
              ),
              DataCell(
                SizedBox(
                  width: 200,
                  child: Text(
                    company.description,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(Text(dateFormat.format(company.createdAt), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CompanyDetailScreen(companyId: company.id),
                          ),
                        );
                      },
                      icon: Icon(Icons.visibility_outlined, size: 20, color: AppColors.royalBlue),
                      tooltip: 'View Details',
                    ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(context, CompanyFormSheet(initial: company));
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Company updated')));
                          _loadCompanies();
                        }
                      },
                      icon: Icon(Icons.edit_outlined, size: 20, color: AppColors.info),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      onPressed: () => _deleteCompany(company),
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

  Future<void> _deleteCompany(Company company) async {
    // Check if company has transactions to show in warning
    final deletionInfo = await _companyService.checkDeletionConstraints(company.id);
    final totalTxns = deletionInfo['totalTransactionCount'] as int;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Company'),
        content: Text(
          'Are you sure you want to delete ${company.name}? '
          'This will also delete:\n'
          '• All associated branches and addresses\n'
          '• All relationships\n'
          '${totalTxns > 0 ? '• $totalTxns associated transaction(s)\n' : ''}'
          '\nThis action cannot be undone.',
        ),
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
      try {
        // Optimistically remove from UI
        setState(() {
          _companies.removeWhere((c) => c.id == company.id);
        });

        await _companyService.delete(company.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Reload to ensure consistency
          _loadCompanies();
        }
      } catch (e) {
        // If delete failed, restore the company in the list
        if (mounted) {
          setState(() {
            _companies.add(company);
            _companies.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          });
          final errorMsg = e.toString().replaceAll('Exception: ', '');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete company: $errorMsg'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }
}
