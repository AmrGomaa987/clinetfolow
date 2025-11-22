import 'package:clientflow/models/invoice.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class InvoiceService {
  static const _table = 'invoices';

  Future<List<Invoice>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => Invoice.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching invoices: $e');
      return [];
    }
  }

  Future<Invoice?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? Invoice.fromJson(data) : null;
    } catch (e) {
      print('Error fetching invoice: $e');
      return null;
    }
  }

  Future<Invoice?> getByTransactionId(String transactionId) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'transaction_id': transactionId});
      return data != null ? Invoice.fromJson(data) : null;
    } catch (e) {
      print('Error fetching invoice by transaction: $e');
      return null;
    }
  }

  Future<Invoice?> create(Invoice invoice) async {
    try {
      final result = await SupabaseService.insert(_table, invoice.toJson());
      return result.isNotEmpty ? Invoice.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating invoice: $e');
      return null;
    }
  }

  Future<Invoice?> update(Invoice invoice) async {
    try {
      final result = await SupabaseService.update(_table, invoice.toJson(), filters: {'id': invoice.id});
      return result.isNotEmpty ? Invoice.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating invoice: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting invoice: $e');
      rethrow;
    }
  }

  Future<List<Invoice>> getByStatus(String status) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'status': status}, orderBy: 'created_at', ascending: false);
      return data.map((json) => Invoice.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching invoices by status: $e');
      return [];
    }
  }

  Future<List<Invoice>> getOverdue() async {
    try {
      final all = await getAll();
      final now = DateTime.now();
      return all.where((inv) => !inv.isPaid && inv.dueDate.isBefore(now)).toList();
    } catch (e) {
      print('Error fetching overdue invoices: $e');
      return [];
    }
  }
}
