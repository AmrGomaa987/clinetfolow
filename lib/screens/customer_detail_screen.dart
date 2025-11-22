import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/customer_phone_service.dart';
import 'package:clientflow/services/customer_address_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/customer_attachment_service.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/models/customer_attachment.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/customer_phone_form_sheet.dart';
import 'package:clientflow/widgets/forms/customer_address_form_sheet.dart';
import 'package:clientflow/widgets/forms/customer_form_sheet.dart';
import 'package:clientflow/core/widgets/attachment_viewer.dart';
import 'package:clientflow/supabase/supabase_config.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerDetailScreen extends StatefulWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> with SingleTickerProviderStateMixin {
  final _customerService = CustomerService();
  final _phoneService = CustomerPhoneService();
  final _addressService = CustomerAddressService();
  final _transactionService = TransactionService();
  final _attachmentService = CustomerAttachmentService();
  
  late TabController _tabController;
  Customer? _customer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadCustomer();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomer() async {
    setState(() => _isLoading = true);
    final customer = await _customerService.getById(widget.customerId);
    setState(() {
      _customer = customer;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_customer?.name ?? 'Customer Details'),
        actions: [
          IconButton(
            onPressed: () async {
              if (_customer == null) return;
              final changed = await showFormSheet<bool>(
                context,
                CustomerFormSheet(initial: _customer),
              );
              if (changed == true) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer updated')));
                  _loadCustomer();
                }
              }
            },
            icon: Icon(Icons.edit_outlined),
            tooltip: 'Edit Customer',
          ),
          const SizedBox(width: 16),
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
                          color: AppColors.royalBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            _customer!.name.substring(0, 1).toUpperCase(),
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppColors.royalBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _customer!.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 16, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  'Joined ${DateFormat('MMM dd, yyyy').format(_customer!.createdAt)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      FutureBuilder(
                        future: _transactionService.getByCustomerId(widget.customerId),
                        builder: (context, snapshot) {
                          final transactions = snapshot.data ?? [];
                          final total = transactions.fold<double>(0.0, (sum, txn) => sum + txn.totalAmount);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Total Spent', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 4),
                              Text(
                                NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(total),
                                style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppColors.success),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        width: 1,
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.royalBlue,
                    unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    indicatorColor: AppColors.royalBlue,
                  tabs: [
                    Tab(text: 'Overview'),
                    Tab(text: 'Phones'),
                    Tab(text: 'Addresses'),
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
                    _buildPhonesTab(),
                    _buildAddressesTab(),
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
          Text('Customer Information', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildInfoRow('Customer ID', widget.customerId),
                  const SizedBox(height: 16),
                  _buildInfoRow('Name', _customer!.name),
                  const SizedBox(height: 16),
                  _buildInfoRow('Created', DateFormat('MMM dd, yyyy').format(_customer!.createdAt)),
                  const SizedBox(height: 16),
                  _buildInfoRow('Last Updated', DateFormat('MMM dd, yyyy').format(_customer!.updatedAt)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhonesTab() {
    return FutureBuilder(
      future: _phoneService.getByCustomerId(widget.customerId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        
        final phones = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Text('Phones', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    final changed = await showFormSheet<bool>(context, CustomerPhoneFormSheet(customerId: widget.customerId));
                    if (changed == true) setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Phone'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (phones.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.phone_outlined, size: 64, color: AppColors.lightTextSecondary),
                    const SizedBox(height: 16),
                    Text('No phone numbers added', style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              )
            else
              ...phones.map((phone) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.royalBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.phone_outlined, color: AppColors.royalBlue, size: 20),
                        ),
                        title: Text(phone.phoneNumber, style: Theme.of(context).textTheme.bodyMedium),
                        subtitle: Text(phone.phoneType, style: Theme.of(context).textTheme.bodySmall),
                        trailing: IconButton(
                          onPressed: () async {
                            final changed = await showFormSheet<bool>(context, CustomerPhoneFormSheet(customerId: widget.customerId, initial: phone));
                            if (changed == true) setState(() {});
                          },
                          icon: Icon(Icons.edit_outlined, size: 20),
                        ),
                      ),
                    ),
                  )),
          ],
        );
      },
    );
  }

  Widget _buildAddressesTab() {
    return FutureBuilder(
      future: _addressService.getByCustomerId(widget.customerId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        
        final addresses = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Text('Addresses', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    final changed = await showFormSheet<bool>(context, CustomerAddressFormSheet(customerId: widget.customerId));
                    if (changed == true) setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Address'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (addresses.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.location_on_outlined, size: 64, color: AppColors.lightTextSecondary),
                    const SizedBox(height: 16),
                    Text('No addresses added', style: Theme.of(context).textTheme.bodyLarge),
                  ],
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
                                Icon(Icons.location_on_outlined, color: AppColors.royalBlue, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(address.addressText, style: Theme.of(context).textTheme.bodyMedium),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    final changed = await showFormSheet<bool>(context, CustomerAddressFormSheet(customerId: widget.customerId, initial: address));
                                    if (changed == true) setState(() {});
                                  },
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                              ],
                            ),
                            if (address.googleMapLink != null && address.googleMapLink!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () async {
                                  final uri = Uri.parse(address.googleMapLink!);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  } else {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Could not open ${address.googleMapLink}')),
                                      );
                                    }
                                  }
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.link_outlined, size: 16, color: AppColors.royalBlue),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        address.googleMapLink!,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.royalBlue,
                                          decoration: TextDecoration.underline,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (address.latitude != null && address.longitude != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Coordinates: ${address.latitude}, ${address.longitude}',
                                style: Theme.of(context).textTheme.bodySmall,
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
    );
  }

  Widget _buildTransactionsTab() {
    return FutureBuilder(
      future: _transactionService.getByCustomerId(widget.customerId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        
        final transactions = snapshot.data!;
        if (transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.lightTextSecondary),
                const SizedBox(height: 16),
                Text('No transactions yet', style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: transactions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final txn = transactions[index];
            return Card(
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.receipt, color: AppColors.royalBlue, size: 20),
                ),
                title: Text(
                  NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(txn.totalAmount),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  DateFormat('MMM dd, yyyy').format(txn.transactionDate),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    txn.paymentType,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.royalBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAttachmentsTab() {
    return FutureBuilder(
      future: _attachmentService.getByCustomerId(widget.customerId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Text('Attachments', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton.icon(onPressed: _uploadCustomerAttachment, icon: const Icon(Icons.upload_file), label: const Text('Upload')),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Center(child: Text('No attachments'))
            else
              ...items.map((a) => Card(
                    child: ListTile(
                      leading: Icon(
                        (a.mimeType?.contains('pdf') ?? false) ? Icons.picture_as_pdf : Icons.image_outlined,
                        color: AppColors.royalBlue,
                      ),
                      title: Text(a.fileName),
                      subtitle: Text(a.mimeType ?? 'Unknown type'),
                      onTap: () {
                        if (a.fileUrl.isNotEmpty) {
                          AttachmentViewer.show(context, url: a.fileUrl, mimeType: a.mimeType ?? 'application/octet-stream');
                        }
                      },
                      trailing: IconButton(onPressed: () => _deleteCustomerAttachment(a), icon: const Icon(Icons.delete_outline)),
                    ),
                  )),
          ],
        );
      },
    );
  }

  Future<void> _uploadCustomerAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'gif', 'pdf'],
      withData: true,
    );
    if (result == null) return;
    final file = result.files.first;
    final data = file.bytes;
    if (data == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to read file')));
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Max size 10 MB')));
      return;
    }
    final id = const Uuid().v4();
    final path = 'attachments/customers/${widget.customerId}/${id}_${file.name}';
    final mime = file.extension == 'pdf' ? 'application/pdf' : 'image/${file.extension}';
    try {
      await SupabaseStorage.uploadBytes(bucket: SupabaseStorage.attachmentsBucket, path: path, bytes: data, contentType: mime, upsert: false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e. Ensure bucket "attachments" exists and storage policies allow uploads.')));
      }
      return;
    }
    final url = await SupabaseStorage.createSignedUrl(bucket: SupabaseStorage.attachmentsBucket, path: path);
    final now = DateTime.now();
    final uploadedBy = SupabaseConfig.auth.currentUser?.id ?? 'anonymous';
    final payload = CustomerAttachment(
      id: id,
      customerId: widget.customerId,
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save attachment metadata. Check database table and RLS.')));
      }
      return;
    }
    if (mounted) setState(() {});
  }

  Future<void> _deleteCustomerAttachment(CustomerAttachment a) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attachment'),
        content: Text('Are you sure you want to delete ${a.fileName}?'),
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

    if (confirmed == true) {
      try {
        // Delete from storage if storage path exists
        if (a.storagePath != null && a.storagePath!.isNotEmpty) {
          try {
            await SupabaseStorage.deleteFile(bucket: SupabaseStorage.attachmentsBucket, path: a.storagePath!);
          } catch (e) {
            print('Error deleting file from storage: $e');
            // Continue with database deletion even if storage deletion fails
          }
        }
        
        await _attachmentService.delete(a.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attachment deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {});
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete attachment: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          flex: 3,
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
