import 'package:clientflow/models/bank_account.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class BankAccountService {
  static const _table = 'bank_accounts';

  Future<List<BankAccount>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => BankAccount.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching bank accounts: $e');
      return [];
    }
  }

  Future<List<BankAccount>> getByCustomerId(String customerId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'customer_id': customerId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => BankAccount.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer bank accounts: $e');
      return [];
    }
  }

  Future<List<BankAccount>> getByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'company_id': companyId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => BankAccount.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company bank accounts: $e');
      return [];
    }
  }

  Future<BankAccount?> create(BankAccount account) async {
    try {
      final result = await SupabaseService.insert(_table, account.toJson());
      return result.isNotEmpty ? BankAccount.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating bank account: $e');
      return null;
    }
  }

  Future<BankAccount?> update(BankAccount account) async {
    try {
      final result = await SupabaseService.update(_table, account.toJson(), filters: {'id': account.id});
      return result.isNotEmpty ? BankAccount.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating bank account: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting bank account: $e');
    }
  }
}
