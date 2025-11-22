import 'package:clientflow/supabase/supabase_config.dart';

class UserCompanyService {
  static const _table = 'user_companies';

  Future<List<String>> getCompanyIdsByUserId(String userId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'user_id': userId});
      return data.map((json) => json['company_id'] as String).toList();
    } catch (e) {
      print('Error fetching user companies: $e');
      return [];
    }
  }

  Future<List<String>> getUserIdsByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'company_id': companyId});
      return data.map((json) => json['user_id'] as String).toList();
    } catch (e) {
      print('Error fetching company users: $e');
      return [];
    }
  }

  Future<void> setUserCompanies(String userId, List<String> companyIds) async {
    try {
      // Delete existing relationships
      await SupabaseService.delete(_table, filters: {'user_id': userId});
      
      // Insert new relationships
      if (companyIds.isNotEmpty) {
        final data = companyIds.map((companyId) => {
          'user_id': userId,
          'company_id': companyId,
        }).toList();
        await SupabaseService.insertMultiple(_table, data);
      }
    } catch (e) {
      print('Error setting user companies: $e');
      throw Exception('Failed to update user companies: $e');
    }
  }

  Future<void> deleteByUserId(String userId) async {
    try {
      await SupabaseService.delete(_table, filters: {'user_id': userId});
    } catch (e) {
      print('Error deleting user companies: $e');
    }
  }
}

