import 'package:clientflow/models/company_branch.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CompanyBranchService {
  static const _table = 'company_branches';

  Future<List<CompanyBranch>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => CompanyBranch.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company branches: $e');
      return [];
    }
  }

  Future<List<CompanyBranch>> getByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'company_id': companyId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => CompanyBranch.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company branches: $e');
      return [];
    }
  }

  Future<CompanyBranch?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? CompanyBranch.fromJson(data) : null;
    } catch (e) {
      print('Error fetching company branch: $e');
      return null;
    }
  }

  Future<CompanyBranch?> create(CompanyBranch branch) async {
    try {
      final result = await SupabaseService.insert(_table, branch.toJson());
      return result.isNotEmpty ? CompanyBranch.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating company branch: $e');
      return null;
    }
  }

  Future<CompanyBranch?> update(CompanyBranch branch) async {
    try {
      final result = await SupabaseService.update(_table, branch.toJson(), filters: {'id': branch.id});
      return result.isNotEmpty ? CompanyBranch.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating company branch: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting company branch: $e');
    }
  }
}
