import 'package:clientflow/models/company.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CompanyService {
  static const _table = 'companies';

  Future<List<Company>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => Company.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching companies: $e');
      return [];
    }
  }

  Future<Company?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? Company.fromJson(data) : null;
    } catch (e) {
      print('Error fetching company: $e');
      return null;
    }
  }

  Future<Company?> create(Company company) async {
    try {
      final result = await SupabaseService.insert(_table, company.toJson());
      return result.isNotEmpty ? Company.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating company: $e');
      return null;
    }
  }

  Future<Company?> update(Company company) async {
    try {
      final result = await SupabaseService.update(_table, company.toJson(), filters: {'id': company.id});
      return result.isNotEmpty ? Company.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating company: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting company: $e');
    }
  }
}
