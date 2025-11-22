import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/models/company.dart';
import 'package:clientflow/models/company_attachment.dart';
import 'package:clientflow/services/company_service.dart';
import 'package:clientflow/services/company_branch_service.dart';
import 'package:clientflow/services/company_attachment_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/customer_phone_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/user_service.dart';
import 'package:clientflow/models/user.dart';
import 'package:clientflow/models/company_branch.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/models/customer_phone.dart';
import 'package:clientflow/screens/customer_detail_screen.dart';
import 'package:clientflow/services/company_address_service.dart';
import 'package:clientflow/services/branch_address_service.dart';
import 'package:clientflow/widgets/forms/company_branch_form_sheet.dart';
import 'package:clientflow/widgets/forms/company_address_form_sheet.dart';
import 'package:clientflow/widgets/forms/branch_address_form_sheet.dart';
import 'package:clientflow/core/widgets/attachment_viewer.dart';
import 'package:clientflow/supabase/supabase_config.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class CompanyDetailScreen extends StatefulWidget {
  final String companyId;
  const CompanyDetailScreen({super.key, required this.companyId});

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen>
    with SingleTickerProviderStateMixin {
  final _companyService = CompanyService();
  final _branchService = CompanyBranchService();
  final _attachmentService = CompanyAttachmentService();
  final _customerService = CustomerService();
  final _customerPhoneService = CustomerPhoneService();
  final _transactionService = TransactionService();
  final _userService = UserService();
  final _addressService = CompanyAddressService();
  final _branchAddressService = BranchAddressService();

  late TabController _tabController;
  Company? _company;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadCompany();
  }

  Future<void> _loadCompany() async {
    setState(() => _isLoading = true);
    final company = await _companyService.getById(widget.companyId);
    setState(() {
      _company = company;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(_company?.name ?? 'Company Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Company',
            onPressed: () => _deleteCompany(),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Icon(Icons.apartment,
                              color: AppColors.success, size: 36),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_company!.name,
                                style:
                                    Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 8),
                            Text(_company!.description,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                        width: 1,
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.royalBlue,
                    unselectedLabelColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    indicatorColor: AppColors.royalBlue,
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Branches'),
                      Tab(text: 'Linked Customers'),
                      Tab(text: 'Transactions'),
                      Tab(text: 'Attachments'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildBranchesTab(),
                      _buildLinkedCustomersTab(),
                      _buildTransactionsTab(),
                      _buildAttachmentsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildInfoRow('Company ID', widget.companyId),
                  const SizedBox(height: 12),
                  _buildInfoRow('Type', _company!.companyType),
                  const SizedBox(height: 12),
                  _buildInfoRow('Created',
                      DateFormat('MMM dd, yyyy').format(_company!.createdAt)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Manager section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: AppColors.royalBlue),
                      const SizedBox(width: 8),
                      Text('Manager',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _reassignManager(),
                        icon: const Icon(Icons.swap_horiz, size: 16),
                        label: const Text('Reassign'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder(
                    future: _company!.managerId != null
                        ? _userService.getById(_company!.managerId!)
                        : Future.value(null),
                    builder: (context, snapshot) {
                      final manager = snapshot.data;
                      if (manager == null) {
                        return Text(
                          'No manager assigned',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.lightTextSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                        );
                      }
                      return Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.royalBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                manager.name.substring(0, 1).toUpperCase(),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: AppColors.royalBlue,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  manager.name,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  manager.email,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.lightTextSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FutureBuilder(
            future: _addressService.getByCompanyId(widget.companyId),
            builder: (context, snapshot) {
              final addresses = snapshot.data ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Addresses',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () async {
                          final changed = await showFormSheet<bool>(
                              context,
                              CompanyAddressFormSheet(
                                  companyId: widget.companyId));
                          if (changed == true) setState(() {});
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Address'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (addresses.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 64,
                                  color: AppColors.lightTextSecondary),
                              const SizedBox(height: 16),
                              Text('No addresses added',
                                  style: Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ...addresses.map((address) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.location_on_outlined,
                                          color: AppColors.royalBlue, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(address.addressText,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium),
                                      ),
                                      IconButton(
                                        onPressed: () async {
                                          final changed =
                                              await showFormSheet<bool>(
                                                  context,
                                                  CompanyAddressFormSheet(
                                                      companyId:
                                                          widget.companyId,
                                                      initial: address));
                                          if (changed == true) setState(() {});
                                        },
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                    ],
                                  ),
                                  if (address.googleMapLink != null &&
                                      address.googleMapLink!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: () async {
                                        final uri =
                                            Uri.parse(address.googleMapLink!);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri,
                                              mode: LaunchMode
                                                  .externalApplication);
                                        } else {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                  content: Text(
                                                      'Could not open ${address.googleMapLink}')),
                                            );
                                          }
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Icon(Icons.link_outlined,
                                              size: 16,
                                              color: AppColors.royalBlue),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              address.googleMapLink!,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.royalBlue,
                                                    decoration: TextDecoration
                                                        .underline,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (address.latitude != null &&
                                      address.longitude != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Coordinates: ${address.latitude}, ${address.longitude}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBranchesTab() {
    return FutureBuilder(
      future: _branchService.getByCompanyId(widget.companyId),
      builder: (context, snapshot) {
        final branches = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Text('Branches', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    final changed = await showFormSheet<bool>(context,
                        CompanyBranchFormSheet(companyId: widget.companyId));
                    if (changed == true) setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Branch'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...branches.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.business_outlined,
                              color: AppColors.royalBlue),
                          title: Text(b.name),
                          subtitle: FutureBuilder(
                            future: _userService.getById(b.representativeId),
                            builder: (context, snap) {
                              final name = snap.data?.name ?? 'Unassigned';
                              return Text('Representative: $name');
                            },
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    _reassignBranchRepresentative(b),
                                icon: const Icon(Icons.swap_horiz, size: 16),
                                label: const Text('Reassign'),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  final changed = await showFormSheet<bool>(
                                      context,
                                      CompanyBranchFormSheet(
                                          companyId: widget.companyId,
                                          initial: b));
                                  if (changed == true) setState(() {});
                                },
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('Addresses',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () async {
                                      final changed = await showFormSheet<bool>(
                                          context,
                                          BranchAddressFormSheet(
                                              branchId: b.id));
                                      if (changed == true) setState(() {});
                                    },
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add Address'),
                                    style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              FutureBuilder(
                                future:
                                    _branchAddressService.getByBranchId(b.id),
                                builder: (context, snapshot) {
                                  final addresses = snapshot.data ?? [];
                                  if (addresses.isEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Text(
                                        'No addresses added',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  AppColors.lightTextSecondary,
                                            ),
                                      ),
                                    );
                                  }
                                  return Column(
                                    children: addresses
                                        .map((address) => Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 12),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: AppColors
                                                          .lightBorder),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                padding:
                                                    const EdgeInsets.all(12),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .location_on_outlined,
                                                            color: AppColors
                                                                .royalBlue,
                                                            size: 18),
                                                        const SizedBox(
                                                            width: 8),
                                                        Expanded(
                                                          child: Text(
                                                              address
                                                                  .addressText,
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .bodyMedium),
                                                        ),
                                                        IconButton(
                                                          onPressed: () async {
                                                            final changed =
                                                                await showFormSheet<
                                                                        bool>(
                                                                    context,
                                                                    BranchAddressFormSheet(
                                                                        branchId: b
                                                                            .id,
                                                                        initial:
                                                                            address));
                                                            if (changed == true)
                                                              setState(() {});
                                                          },
                                                          icon: const Icon(
                                                              Icons
                                                                  .edit_outlined,
                                                              size: 18),
                                                          padding:
                                                              EdgeInsets.zero,
                                                          constraints:
                                                              const BoxConstraints(),
                                                        ),
                                                      ],
                                                    ),
                                                    if (address.googleMapLink !=
                                                            null &&
                                                        address.googleMapLink!
                                                            .isNotEmpty) ...[
                                                      const SizedBox(height: 8),
                                                      InkWell(
                                                        onTap: () async {
                                                          final uri = Uri.parse(
                                                              address
                                                                  .googleMapLink!);
                                                          if (await canLaunchUrl(
                                                              uri)) {
                                                            await launchUrl(uri,
                                                                mode: LaunchMode
                                                                    .externalApplication);
                                                          } else {
                                                            if (mounted) {
                                                              ScaffoldMessenger
                                                                      .of(context)
                                                                  .showSnackBar(
                                                                SnackBar(
                                                                    content: Text(
                                                                        'Could not open ${address.googleMapLink}')),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                                Icons
                                                                    .link_outlined,
                                                                size: 14,
                                                                color: AppColors
                                                                    .royalBlue),
                                                            const SizedBox(
                                                                width: 4),
                                                            Expanded(
                                                              child: Text(
                                                                address
                                                                    .googleMapLink!,
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .bodySmall
                                                                    ?.copyWith(
                                                                      color: AppColors
                                                                          .royalBlue,
                                                                      decoration:
                                                                          TextDecoration
                                                                              .underline,
                                                                    ),
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                    if (address.latitude !=
                                                            null &&
                                                        address.longitude !=
                                                            null) ...[
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        'Coordinates: ${address.latitude}, ${address.longitude}',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ))
                                        .toList(),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }

  Widget _buildLinkedCustomersTab() {
    return FutureBuilder(
      future: _transactionService.getByCompanyId(widget.companyId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        final txns = snapshot.data!;
        final customerIds = txns
            .where((e) => e.customerId != null)
            .map((e) => e.customerId!)
            .toSet()
            .toList();

        if (customerIds.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline,
                    size: 64, color: AppColors.lightTextSecondary),
                const SizedBox(height: 16),
                Text('No linked customers',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Customers will appear here once transactions are created',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(24),
          children: customerIds.map((customerId) {
            // Get transactions for this customer
            final customerTxns =
                txns.where((t) => t.customerId == customerId).toList();
            final transactionCount = customerTxns.length;
            final totalAmount =
                customerTxns.fold<double>(0.0, (sum, t) => sum + t.totalAmount);

            return FutureBuilder(
              future: Future.wait([
                _customerService.getById(customerId),
                _customerPhoneService.getByCustomerId(customerId),
              ]),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return Card(
                    child: ListTile(
                      leading: CircularProgressIndicator(),
                      title: Text('Loading...'),
                    ),
                  );
                }

                final customer = snap.data![0] as Customer?;
                final phones = snap.data![1] as List<CustomerPhone>;
                final primaryPhone =
                    phones.isNotEmpty ? phones.first.phoneNumber : null;

                if (customer == null) {
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.error_outline, color: Colors.red),
                      title: Text('Customer not found'),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CustomerDetailScreen(customerId: customer.id),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.royalBlue
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      customer.name
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: AppColors.royalBlue,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        customer.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      if (primaryPhone != null) ...[
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.phone_outlined,
                                                size: 14,
                                                color: AppColors
                                                    .lightTextSecondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              primaryPhone,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right,
                                    color: AppColors.lightTextSecondary),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(height: 1),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    Icons.receipt_long_outlined,
                                    'Transactions',
                                    transactionCount.toString(),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    Icons.attach_money_outlined,
                                    'Total Amount',
                                    NumberFormat.currency(
                                            symbol: '\$', decimalDigits: 0)
                                        .format(totalAmount),
                                  ),
                                ),
                              ],
                            ),
                            if (customerTxns.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Last Transaction: ${DateFormat('MMM dd, yyyy').format(customerTxns.first.transactionDate)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.lightTextSecondary,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStatCard(
      BuildContext context, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.royalBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.royalBlue),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.lightTextSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.royalBlue,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab() {
    return FutureBuilder(
      future: _transactionService.getByCompanyId(widget.companyId),
      builder: (context, snapshot) {
        final txns = snapshot.data ?? [];
        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: txns.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final t = txns[i];
            return Card(
              child: ListTile(
                leading: Icon(Icons.receipt_long, color: AppColors.royalBlue),
                title: Text(
                    NumberFormat.currency(symbol: '\$', decimalDigits: 0)
                        .format(t.totalAmount)),
                subtitle:
                    Text(DateFormat('MMM dd, yyyy').format(t.transactionDate)),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAttachmentsTab() {
    return FutureBuilder(
      future: _attachmentService.getByCompanyId(widget.companyId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Text('Attachments',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(
                    onPressed: _uploadCompanyAttachment,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload')),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Center(child: Text('No attachments'))
            else
              ...items.map((a) => Card(
                    child: ListTile(
                      leading: Icon(
                        a.mimeType.contains('pdf')
                            ? Icons.picture_as_pdf
                            : Icons.image_outlined,
                        color: AppColors.royalBlue,
                      ),
                      title: Text(a.fileName),
                      subtitle: Text(a.mimeType),
                      onTap: () => AttachmentViewer.show(context,
                          url: a.fileUrl, mimeType: a.mimeType),
                      trailing: IconButton(
                          onPressed: () => _deleteCompanyAttachment(a),
                          icon: const Icon(Icons.delete_outline)),
                    ),
                  )),
          ],
        );
      },
    );
  }

  Future<void> _uploadCompanyAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'gif', 'pdf'],
      withData: true,
    );
    if (result == null) return;
    final file = result.files.first;
    final data = file.bytes;
    if (data == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Failed to read file')));
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Max size 10 MB')));
      return;
    }
    final id = const Uuid().v4();
    final path = 'attachments/companies/${widget.companyId}/${id}_${file.name}';
    final mime =
        file.extension == 'pdf' ? 'application/pdf' : 'image/${file.extension}';
    try {
      await SupabaseStorage.uploadBytes(
          bucket: SupabaseStorage.attachmentsBucket,
          path: path,
          bytes: data,
          contentType: mime,
          upsert: false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Upload failed: $e. Ensure bucket "attachments" exists and storage policies allow uploads.')));
      }
      return;
    }
    final url = await SupabaseStorage.createSignedUrl(
        bucket: SupabaseStorage.attachmentsBucket, path: path);
    final now = DateTime.now();
    final uploadedBy = SupabaseConfig.auth.currentUser?.id ?? 'anonymous';
    final payload = CompanyAttachment(
      id: id,
      ownerId: widget.companyId,
      fileName: file.name,
      fileUrl: url,
      storagePath: path,
      mimeType: mime,
      uploadedAt: now,
      uploadedBy: uploadedBy,
    );
    final created = await _attachmentService.create(payload);
    if (created == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Failed to save attachment metadata. Check database table and RLS.')));
      }
      return;
    }
    if (mounted) setState(() {});
  }

  Future<void> _deleteCompanyAttachment(CompanyAttachment a) async {
    await SupabaseStorage.deleteFile(
        bucket: SupabaseStorage.attachmentsBucket, path: a.storagePath);
    await _attachmentService.delete(a.id);
    if (mounted) setState(() {});
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
            width: 160,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }

  Future<void> _reassignManager() async {
    final users = await _userService.getAll();
    if (users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No users available. Create a user first.')),
      );
      return;
    }

    final selectedUser = await showDialog<CRMUser?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reassign Manager'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isCurrentManager = user.id == _company?.managerId;
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCurrentManager
                        ? AppColors.royalBlue.withValues(alpha: 0.2)
                        : AppColors.royalBlue.withValues(alpha: 0.1),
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
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: isCurrentManager
                    ? const Chip(
                        label: Text('Current'),
                        labelPadding: EdgeInsets.symmetric(horizontal: 8))
                    : null,
                onTap: () => Navigator.pop(context, user),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedUser != null && mounted) {
      try {
        final updated = await _companyService.update(
          _company!.copyWith(
            managerId: selectedUser.id,
            updatedAt: DateTime.now(),
          ),
        );
        if (updated != null) {
          setState(() {
            _company = updated;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Manager reassigned to ${selectedUser.name}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to reassign manager: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _reassignBranchRepresentative(CompanyBranch branch) async {
    final users = await _userService.getAll();
    if (users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No users available. Create a user first.')),
      );
      return;
    }

    final selectedUser = await showDialog<CRMUser?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reassign Representative for ${branch.name}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isCurrentRep = user.id == branch.representativeId;
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCurrentRep
                        ? AppColors.royalBlue.withValues(alpha: 0.2)
                        : AppColors.royalBlue.withValues(alpha: 0.1),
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
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: isCurrentRep
                    ? const Chip(
                        label: Text('Current'),
                        labelPadding: EdgeInsets.symmetric(horizontal: 8))
                    : null,
                onTap: () => Navigator.pop(context, user),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedUser != null && mounted) {
      try {
        final updated = await _branchService.update(
          branch.copyWith(
            representativeId: selectedUser.id,
            updatedAt: DateTime.now(),
          ),
        );
        if (updated != null) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Representative reassigned to ${selectedUser.name}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to reassign representative: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteCompany() async {
    // Check if company has transactions to show in warning
    final deletionInfo =
        await _companyService.checkDeletionConstraints(widget.companyId);
    final totalTxns = deletionInfo['totalTransactionCount'] as int;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Company'),
        content: Text(
          'Are you sure you want to delete ${_company?.name}? '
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
        await _companyService.delete(widget.companyId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return to previous screen
        }
      } catch (e) {
        if (mounted) {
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
