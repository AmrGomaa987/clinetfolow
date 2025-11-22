import 'package:clientflow/models/employee.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class EmployeeService {
  static const _table = 'employees';

  Future<List<Employee>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => Employee.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Employee?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? Employee.fromJson(data) : null;
    } catch (e) {
      return null;
    }
  }

  Future<Employee?> create(Employee employee) async {
    try {
      final result = await SupabaseService.insert(_table, employee.toJson());
      return result.isNotEmpty ? Employee.fromJson(result.first) : null;
    } catch (e) {
      return null;
    }
  }

  Future<Employee?> update(Employee employee) async {
    try {
      final result = await SupabaseService.update(_table, employee.toJson(), filters: {'id': employee.id});
      return result.isNotEmpty ? Employee.fromJson(result.first) : null;
    } catch (e) {
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
    }
  }
}