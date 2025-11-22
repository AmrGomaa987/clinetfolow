import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';
import 'package:clientflow/services/customer_service.dart';
import 'package:clientflow/services/customer_phone_service.dart';
import 'package:clientflow/services/transaction_service.dart';
import 'package:clientflow/models/customer.dart';
import 'package:clientflow/models/customer_phone.dart';
import 'package:clientflow/screens/customer_detail_screen.dart';
import 'package:intl/intl.dart';
import 'package:clientflow/widgets/forms/form_sheet_scaffold.dart';
import 'package:clientflow/widgets/forms/customer_form_sheet.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _customerService = CustomerService();
  final _phoneService = CustomerPhoneService();
  final _transactionService = TransactionService();
  List<Customer> _customers = [];
  Map<String, List<CustomerPhone>> _customerPhones = {}; // Cache phone numbers by customer ID
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    final customers = await _customerService.getAll();
    
    // Preload all phone numbers for all customers
    final phoneMap = <String, List<CustomerPhone>>{};
    for (var customer in customers) {
      try {
        final phones = await _phoneService.getByCustomerId(customer.id);
        phoneMap[customer.id] = phones;
      } catch (e) {
        print('Error loading phones for customer ${customer.id}: $e');
        phoneMap[customer.id] = [];
      }
    }
    
    setState(() {
      _customers = customers;
      _customerPhones = phoneMap;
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
                'Customers',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  final changed = await showFormSheet<bool>(
                    context,
                    const CustomerFormSheet(),
                  );
                  if (changed == true) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer created')));
                    _loadCustomers();
                  }
                },
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text('Add Customer'),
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
                : _buildCustomerTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerTable() {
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
          DataColumn(label: Text('Customer Name', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Phone', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Transactions', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Total Spent', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Joined Date', style: Theme.of(context).textTheme.titleSmall)),
          DataColumn(label: Text('Actions', style: Theme.of(context).textTheme.titleSmall)),
        ],
        rows: _customers.map((customer) {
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
                          customer.name.substring(0, 1).toUpperCase(),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.royalBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(customer.name, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              DataCell(
                Builder(
                  builder: (context) {
                    final phones = _customerPhones[customer.id] ?? [];
                    if (phones.isEmpty) {
                      return Text('No phone', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.lightTextSecondary, fontStyle: FontStyle.italic));
                    }
                    // Get first phone (or primary if phone_type is 'primary')
                    final primaryPhone = phones.firstWhere(
                      (p) => p.phoneType.toLowerCase() == 'primary',
                      orElse: () => phones.first,
                    );
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_outlined, size: 14, color: AppColors.lightTextSecondary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            primaryPhone.phoneNumber,
                            style: Theme.of(context).textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (phones.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              '+${phones.length - 1}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.lightTextSecondary,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _transactionService.getByCustomerId(customer.id),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.length ?? 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.royalBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        count.toString(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.royalBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
              DataCell(
                FutureBuilder(
                  future: _transactionService.getByCustomerId(customer.id),
                  builder: (context, snapshot) {
                    final total = snapshot.data?.fold<double>(0.0, (sum, txn) => sum + txn.totalAmount) ?? 0.0;
                    return Text(
                      NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(total),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    );
                  },
                ),
              ),
              DataCell(Text(dateFormat.format(customer.createdAt), style: Theme.of(context).textTheme.bodySmall)),
  DataCell(
    Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CustomerDetailScreen(customerId: customer.id),
              ),
            );
          },
          icon: Icon(Icons.visibility_outlined, size: 20, color: AppColors.royalBlue),
          tooltip: 'View Details',
        ),
                    IconButton(
                      onPressed: () async {
                        final changed = await showFormSheet<bool>(
                          context,
                          CustomerFormSheet(initial: customer),
                        );
                        if (changed == true) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer updated')));
                          _loadCustomers();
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
