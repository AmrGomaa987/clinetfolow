import 'package:clientflow/models/customer_attachment.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CustomerAttachmentService {
  static const _table = 'customer_attachments';

  Future<List<CustomerAttachment>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'uploaded_at', ascending: false);
      return data.map((json) => CustomerAttachment.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer attachments: $e');
      return [];
    }
  }

  Future<List<CustomerAttachment>> getByCustomerId(String customerId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'customer_id': customerId}, orderBy: 'uploaded_at', ascending: false);
      return data.map((json) => CustomerAttachment.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customer attachments: $e');
      return [];
    }
  }

  Future<CustomerAttachment?> create(CustomerAttachment attachment) async {
    try {
      final result = await SupabaseService.insert(_table, attachment.toJson());
      return result.isNotEmpty ? CustomerAttachment.fromJson(result.first) : null;
    } catch (e) {
      print('Error creating customer attachment: $e');
      return null;
    }
  }

  Future<void> delete(String id) async {
    try {
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting customer attachment: $e');
    }
  }
}
