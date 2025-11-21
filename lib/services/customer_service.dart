import 'package:clientflow/models/customer.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CustomerService {
  static const _table = 'customers';

  Future<List<Customer>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => Customer.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customers: $e');
      return [];
    }
  }

  Future<Customer?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? Customer.fromJson(data) : null;
    } catch (e) {
      print('Error fetching customer: $e');
      return null;
    }
  }

  Future<Customer?> create(Customer customer) async {
    try {
      final result = await SupabaseService.insert(_table, customer.toJson());
      return result.isNotEmpty ? Customer.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating customer: $e');
      return null;
    }
  }

  Future<Customer?> update(Customer customer) async {
    try {
      final result = await SupabaseService.update(_table, customer.toJson(), filters: {'id': customer.id});
      return result.isNotEmpty ? Customer.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating customer: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting customer: $e');
    }
  }
}
