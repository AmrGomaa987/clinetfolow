import 'package:clientflow/models/transaction.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class TransactionService {
  static const _table = 'transactions';

  Future<List<CRMTransaction>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'transaction_date', ascending: false);
      return data.map((json) => CRMTransaction.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching transactions: $e');
      return [];
    }
  }

  Future<CRMTransaction?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? CRMTransaction.fromJson(data) : null;
    } catch (e) {
      print('Error fetching transaction: $e');
      return null;
    }
  }

  Future<List<CRMTransaction>> getByCustomerId(String customerId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'customer_id': customerId}, orderBy: 'transaction_date', ascending: false);
      return data.map((json) => CRMTransaction.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer transactions: $e');
      return [];
    }
  }

  Future<List<CRMTransaction>> getByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'company_id': companyId}, orderBy: 'transaction_date', ascending: false);
      return data.map((json) => CRMTransaction.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching company transactions: $e');
      return [];
    }
  }

  Future<CRMTransaction?> create(CRMTransaction transaction) async {
    try {
      final result = await SupabaseService.insert(_table, transaction.toJson());
      return result.isNotEmpty ? CRMTransaction.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating transaction: $e');
      return null;
    }
  }

  Future<CRMTransaction?> update(CRMTransaction transaction) async {
    try {
      final result = await SupabaseService.update(_table, transaction.toJson(), filters: {'id': transaction.id});
      return result.isNotEmpty ? CRMTransaction.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating transaction: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting transaction: $e');
    }
  }
}
