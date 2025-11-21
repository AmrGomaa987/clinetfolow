import 'package:clientflow/models/transaction_item.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class TransactionItemService {
  static const _table = 'transaction_items';

  Future<List<TransactionItem>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => TransactionItem.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching transaction items: $e');
      return [];
    }
  }

  Future<List<TransactionItem>> getByTransactionId(String transactionId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'transaction_id': transactionId}, orderBy: 'created_at', ascending: false);
      return data.map((json) => TransactionItem.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching transaction items: $e');
      return [];
    }
  }

  Future<TransactionItem?> create(TransactionItem item) async {
    try {
      final result = await SupabaseService.insert(_table, item.toJson());
      return result.isNotEmpty ? TransactionItem.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating transaction item: $e');
      return null;
    }
  }

  Future<TransactionItem?> update(TransactionItem item) async {
    try {
      final result = await SupabaseService.update(_table, item.toJson(), filters: {'id': item.id});
      return result.isNotEmpty ? TransactionItem.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating transaction item: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting transaction item: $e');
    }
  }
}
