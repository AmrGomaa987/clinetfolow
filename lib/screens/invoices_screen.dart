import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/models/invoice.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/invoice_form_sheet.dart';
import 'package:clientflow/screens/invoice_detail_screen.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final _invoiceService = InvoiceService();
  final _transactionService = TransactionService();
  final _customerService = CustomerService();
  List<Invoice> _invoices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() => _isLoading = true);
    final invoices = await _invoiceService.getAll();
    setState(() {
      _invoices = invoices;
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
              Text('Invoices', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () async {
                  // Export invoices as CSV
                  final invoices = await _invoiceService.getAll();
                  if (invoices.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No invoices to export')));
                    return;
                  }
                  
                  final csv = StringBuffer();
                  csv.writeln('Invoice Number,Transaction ID,Customer,Amount,Due Date,Status,Paid Date');
                  
                  for (var invoice in invoices) {
                    final transaction = await _transactionService.getById(invoice.transactionId);
                    String customerName = 'N/A';
                    if (transaction?.customerId != null) {
                      final customer = await _customerService.getById(transaction!.customerId!);
                      customerName = customer?.name ?? 'N/A';
                    }
                    
                    csv.writeln([
                      invoice.invoiceNumber,
                      invoice.transactionId.substring(0, 8),
                      customerName,
                      invoice.totalAmount.toStringAsFixed(2),
                      DateFormat('yyyy-MM-dd').format(invoice.dueDate),
                      invoice.status,
                      invoice.paidDate != null ? DateFormat('yyyy-MM-dd').format(invoice.paidDate!) : '',
                    ].join(','));
                  }
                  
                  // In a real app, you would download this file
                  // For now, show a dialog with the CSV content
                  if (mounted) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Export Invoices'),
                        content: SingleChildScrollView(
                          child: SelectableText(csv.toString()),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Exported ${invoices.length} invoices')),
                    );
                  }
                },
                icon: Icon(Icons.download, size: 20),
                label: Text('Export'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(context, const InvoiceFormSheet());
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice created')));
                    _loadInvoices();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('New Invoice'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: _isLoading
                ? Padding(padding: const EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                : _buildInvoiceTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceTable() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).brightness == Brightness.dark ? AppColors.darkElevated : AppColors.lightCard,
        ),
        columns: [
          DataColumn(label: Text('Invoice #', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Customer', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Amount', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Due Date', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Status', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _invoices.map((invoice) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Icon(Icons.description_outlined, size: 20, color: AppColors.royalBlue),
                    const SizedBox(width: 8),
                    Text(invoice.invoiceNumber, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _transactionService.getById(invoice.transactionId).then((txn) async {
                    if (txn != null && txn.customerId != null) {
                      final customer = await _customerService.getById(txn.customerId!);
                      return customer?.name ?? 'Unknown';
                    } else if (txn != null && txn.buyerCompanyId != null) {
                      // Company to company transaction
                      return 'Company Transaction';
                    }
                    return 'Unknown';
                  }),
                  builder: (context, snapshot) {
                    final name = snapshot.data ?? 'Loading...';
                    return Text(name, style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
              ),
              DataCell(
                Text(
                  currencyFormat.format(invoice.totalAmount),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              DataCell(Text(dateFormat.format(invoice.dueDate), style: Theme.of(context).textTheme.bodySmall)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: invoice.isPaid
                        ? AppColors.success.withValues(alpha: 0.1)
                        : invoice.isOverdue
                            ? AppColors.error.withValues(alpha: 0.1)
                            : AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    invoice.isPaid
                        ? 'Paid'
                        : invoice.isOverdue
                            ? 'Overdue'
                            : 'Unpaid',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: invoice.isPaid
                          ? AppColors.success
                          : invoice.isOverdue
                              ? AppColors.error
                              : AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InvoiceDetailScreen(invoiceId: invoice.id),
                          ),
                        ).then((_) => _loadInvoices());
                      },
                      icon: Icon(Icons.visibility_outlined, size: 20, color: AppColors.royalBlue),
                      tooltip: 'View Invoice',
                    ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(context, InvoiceFormSheet(initial: invoice));
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice updated')));
                          _loadInvoices();
                        }
                      },
                      icon: Icon(Icons.edit_outlined, size: 20, color: AppColors.info),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      onPressed: () => _deleteInvoice(invoice),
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

  Future<void> _deleteInvoice(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Are you sure you want to delete invoice ${invoice.invoiceNumber}?'),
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
          _invoices.removeWhere((i) => i.id == invoice.id);
        });

        await _invoiceService.delete(invoice.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadInvoices();
        }
      } catch (e) {
        // If delete failed, restore the invoice in the list
        if (mounted) {
          setState(() {
            _invoices.add(invoice);
            _invoices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete invoice: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
