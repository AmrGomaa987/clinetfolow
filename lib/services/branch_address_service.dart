import 'package:clientflow/models/branch_address.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class BranchAddressService {
  static const _table = 'branch_addresses';

  Future<List<BranchAddress>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => BranchAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching branch addresses: $e');
      return [];
    }
  }

  Future<List<BranchAddress>> getByBranchId(String branchId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'branch_id': branchId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => BranchAddress.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching branch addresses: $e');
      return [];
    }
  }

  Future<BranchAddress?> create(BranchAddress address) async {
    try {
      final result = await SupabaseService.insert(_table, address.toJson());
      return result.isNotEmpty ? BranchAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating branch address: $e');
      return null;
    }
  }

  Future<BranchAddress?> update(BranchAddress address) async {
    try {
      final result = await SupabaseService.update(_table, address.toJson(), filters: {'id': address.id});
      return result.isNotEmpty ? BranchAddress.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating branch address: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting branch address: $e');
    }
  }
}
