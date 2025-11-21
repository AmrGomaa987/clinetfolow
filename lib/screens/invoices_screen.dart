import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/invoice_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/models/invoice.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/invoice_form_sheet.dart';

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
                onPressed: () {},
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
    final now = DateTime.now();
    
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
          final isOverdue = invoice.dueDate.isBefore(now);
          final isPending = invoice.dueDate.isAfter(now);
          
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
                    if (txn != null) {
                      final customer = await _customerService.getById(txn.customerId);
                      return customer?.name ?? 'Unknown';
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
                    color: isOverdue
                        ? AppColors.error.withValues(alpha: 0.1)
                        : AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isOverdue ? 'Overdue' : 'Pending',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isOverdue ? AppColors.error : AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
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
                      icon: Icon(Icons.download, size: 20, color: AppColors.success),
                      tooltip: 'Download',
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
