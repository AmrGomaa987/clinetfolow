import 'package:clientflow/models/user.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class UserService {
  static const _table = 'users';
  static const _companiesTable = 'companies';
  static const _branchesTable = 'company_branches';

  Future<List<CRMUser>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => CRMUser.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  Future<CRMUser?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? CRMUser.fromJson(data) : null;
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  Future<CRMUser?> create(CRMUser user) async {
    try {
      final result = await SupabaseService.insert(_table, user.toJson());
      return result.isNotEmpty ? CRMUser.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  Future<CRMUser?> update(CRMUser user) async {
    try {
      final result = await SupabaseService.update(_table, user.toJson(), filters: {'id': user.id});
      return result.isNotEmpty ? CRMUser.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating user: $e');
      return null;
    }
  }

  /// Check if user can be deleted (not referenced as manager or representative)
  Future<Map<String, dynamic>> checkDeletionConstraints(String userId) async {
    try {
      // Check if user is a manager of any companies
      final companies = await SupabaseService.select(
        _companiesTable,
        filters: {'manager_id': userId},
      );
      
      // Check if user is a representative of any branches
      final branches = await SupabaseService.select(
        _branchesTable,
        filters: {'representative_id': userId},
      );
      
      return {
        'canDelete': companies.isEmpty && branches.isEmpty,
        'isManagerOf': companies.length,
        'isRepresentativeOf': branches.length,
        'companyNames': companies.map((c) => c['name'] as String).toList(),
        'branchNames': branches.map((b) => b['name'] as String).toList(),
      };
    } catch (e) {
      print('Error checking deletion constraints: $e');
      // If check fails, allow deletion attempt (will fail with proper error)
      return {
        'canDelete': true,
        'isManagerOf': 0,
        'isRepresentativeOf': 0,
        'companyNames': <String>[],
        'branchNames': <String>[],
      };
    }
  }

  /// Delete user after clearing references
  /// Note: manager_id is NOT NULL, so we need to reassign or make it nullable first
  /// This method will throw an error if manager_id cannot be cleared
  Future<void> deleteWithCleanup(String id, {String? newManagerId}) async {
    try {
      // First, handle manager references
      final companies = await SupabaseService.select(
        _companiesTable,
        filters: {'manager_id': id},
      );
      
      if (companies.isNotEmpty) {
        if (newManagerId == null) {
          // Try to make manager_id nullable first (this might fail if constraint exists)
          // For now, we'll require a new manager to be provided
          throw Exception(
            'Cannot delete user: They are a manager of ${companies.length} company(ies). '
            'Please reassign these companies to another manager first, or provide a new manager ID.'
          );
        }
        
        // Reassign companies to new manager
        for (var company in companies) {
          await SupabaseService.update(
            _companiesTable,
            {'manager_id': newManagerId},
            filters: {'id': company['id']},
          );
        }
      }
      
      // Handle representative references (branches require representative, so we can't just set to null)
      final branches = await SupabaseService.select(
        _branchesTable,
        filters: {'representative_id': id},
      );
      if (branches.isNotEmpty) {
        if (newManagerId == null) {
          throw Exception(
            'Cannot delete user: They are a representative of ${branches.length} branch(es). '
            'Please reassign these branches to another representative first.'
          );
        }
        
        // Reassign branches to new representative
        for (var branch in branches) {
          await SupabaseService.update(
            _branchesTable,
            {'representative_id': newManagerId},
            filters: {'id': branch['id']},
          );
        }
      }
      
      // Now delete the user
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting user with cleanup: $e');
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting user: $e');
      rethrow; // Re-throw so the UI can handle the error
    }
  }
}
