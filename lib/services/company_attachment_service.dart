import 'package:clientflow/models/company_attachment.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CompanyAttachmentService {
  static const _table = 'company_attachments';

  Future<List<CompanyAttachment>> getByCompanyId(String companyId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'owner_id': companyId}, orderBy: 'uploaded_at', ascending: false);
      return data.map((json) => CompanyAttachment.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<CompanyAttachment?> create(CompanyAttachment attachment) async {
    try {
      final result = await SupabaseService.insert(_table, attachment.toJson());
      return result.isNotEmpty ? CompanyAttachment.fromJson(result.first) : null;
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