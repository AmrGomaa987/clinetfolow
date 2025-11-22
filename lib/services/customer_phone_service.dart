import 'package:clientflow/models/customer_phone.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CustomerPhoneService {
  static const _table = 'customer_phones';

  Future<List<CustomerPhone>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => CustomerPhone.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer phones: $e');
      return [];
    }
  }

  Future<List<CustomerPhone>> getByCustomerId(String customerId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'customer_id': customerId}, orderBy: 'created_at', ascending: false);
      print('Fetched ${data.length} phones for customer $customerId');
      final phones = data.map((json) {
        try {
          return CustomerPhone.fromJson(json);
        } catch (e) {
          print('Error parsing phone JSON: $e, JSON: $json');
          rethrow;
        }
      }).toList();
      return phones;
    } catch (e) {
      print('Error fetching customer phones for customer $customerId: $e');
      rethrow; // Re-throw to let FutureBuilder handle the error
    }
  }

  Future<CustomerPhone?> create(CustomerPhone phone) async {
    try {
      final result = await SupabaseService.insert(_table, phone.toJson());
      return result.isNotEmpty ? CustomerPhone.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating customer phone: $e');
      return null;
    }
  }

  Future<CustomerPhone?> update(CustomerPhone phone) async {
    try {
      final result = await SupabaseService.update(_table, phone.toJson(), filters: {'id': phone.id});
      return result.isNotEmpty ? CustomerPhone.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating customer phone: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting customer phone: $e');
    }
  }
}
