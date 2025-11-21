import 'package:clientflow/models/customer_address.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CustomerAddressService {
  static const _table = 'customer_addresses';

  Future<List<CustomerAddress>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => CustomerAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer addresses: $e');
      return [];
    }
  }

  Future<List<CustomerAddress>> getByCustomerId(String customerId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'customer_id': customerId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => CustomerAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer addresses: $e');
      return [];
    }
  }

  Future<CustomerAddress?> create(CustomerAddress address) async {
    try {
      final result = await SupabaseService.insert(_table, address.toJson());
      return result.isNotEmpty ? CustomerAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating customer address: $e');
      return null;
    }
  }

  Future<CustomerAddress?> update(CustomerAddress address) async {
    try {
      final result = await SupabaseService.update(_table, address.toJson(), filters: {'id': address.id});
      return result.isNotEmpty ? CustomerAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating customer address: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting customer address: $e');
    }
  }
}
