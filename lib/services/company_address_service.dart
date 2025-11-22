import 'package:clientflow/models/company_address.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CompanyAddressService {
  static const _table = 'company_addresses';

  Future<List<CompanyAddress>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => CompanyAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company addresses: $e');
      return [];
    }
  }

  Future<List<CompanyAddress>> getByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'company_id': companyId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => CompanyAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company addresses: $e');
      return [];
    }
  }

  Future<CompanyAddress?> create(CompanyAddress address) async {
    try {
      final result = await SupabaseService.insert(_table, address.toJson());
      return result.isNotEmpty ? CompanyAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating company address: $e');
      return null;
    }
  }

  Future<CompanyAddress?> update(CompanyAddress address) async {
    try {
      final result = await SupabaseService.update(_table, address.toJson(), filters: {'id': address.id});
      return result.isNotEmpty ? CompanyAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating company address: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting company address: $e');
    }
  }
}

