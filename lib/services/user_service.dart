import 'package:clientflow/models/user.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class UserService {
  static const _table = 'users';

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

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting user: $e');
    }
  }
}
