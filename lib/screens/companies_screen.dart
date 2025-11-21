import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/models/company.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/company_form_sheet.dart';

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
                      onPressed: () {},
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
