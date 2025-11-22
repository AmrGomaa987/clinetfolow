import 'package:clientflow/models/company.dart';
import 'package:clientflow/supabase/supabase_config.dart';

class CompanyService {
  static const _table = 'companies';
  static const _transactionsTable = 'transactions';

  Future<List<Company>> getAll() async {
    try {
      final data = await SupabaseService.select(_table, orderBy: 'created_at', ascending: false);
      return data.map((json) => Company.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching companies: $e');
      return [];
    }
  }

  Future<Company?> getById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(_table, filters: {'id': id});
      return data != null ? Company.fromJson(data) : null;
    } catch (e) {
      print('Error fetching company: $e');
      return null;
    }
  }

  Future<Company?> create(Company company) async {
    try {
      final result = await SupabaseService.insert(_table, company.toJson());
      return result.isNotEmpty ? Company.fromJson(result.first) : null;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<Company?> update(Company company) async {
    try {
      final result = await SupabaseService.update(_table, company.toJson(), filters: {'id': company.id});
      return result.isNotEmpty ? Company.fromJson(result.first) : null;
    } catch (e) {
      print('Error updating company: $e');
      return null;
    }
  }

  /// Check if company can be deleted (not referenced in transactions)
  Future<Map<String, dynamic>> checkDeletionConstraints(String companyId) async {
    try {
      // Check if company is referenced as seller in transactions
      final sellerTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'seller_company_id': companyId},
      );
      
      // Check if company is referenced as buyer in transactions
      final buyerTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'buyer_company_id': companyId},
      );
      
      // Check legacy company_id field
      final legacyTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'company_id': companyId},
      );
      
      final totalTransactions = sellerTransactions.length + buyerTransactions.length + legacyTransactions.length;
      
      return {
        'canDelete': totalTransactions == 0,
        'sellerTransactionCount': sellerTransactions.length,
        'buyerTransactionCount': buyerTransactions.length,
        'legacyTransactionCount': legacyTransactions.length,
        'totalTransactionCount': totalTransactions,
      };
    } catch (e) {
      print('Error checking deletion constraints: $e');
      // If check fails, allow deletion attempt (will fail with proper error)
      return {
        'canDelete': true,
        'sellerTransactionCount': 0,
        'buyerTransactionCount': 0,
        'legacyTransactionCount': 0,
        'totalTransactionCount': 0,
      };
    }
  }

  Future<void> delete(String id) async {
    try {
      // First, delete all transactions associated with this company
      // Get all transactions where company is seller, buyer, or in legacy company_id
      final sellerTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'seller_company_id': id},
      );
      final buyerTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'buyer_company_id': id},
      );
      final legacyTransactions = await SupabaseService.select(
        _transactionsTable,
        filters: {'company_id': id},
      );
      
      // Collect all unique transaction IDs
      final allTransactionIds = <String>{};
      for (var txn in sellerTransactions) {
        allTransactionIds.add(txn['id'] as String);
      }
      for (var txn in buyerTransactions) {
        allTransactionIds.add(txn['id'] as String);
      }
      for (var txn in legacyTransactions) {
        allTransactionIds.add(txn['id'] as String);
      }
      
      // Delete all associated transactions
      for (var txnId in allTransactionIds) {
        try {
          await SupabaseService.delete(_transactionsTable, filters: {'id': txnId});
        } catch (e) {
          print('Error deleting transaction $txnId: $e');
          // Continue with other transactions even if one fails
        }
      }
      
      // Now delete the company
      await SupabaseService.delete(_table, filters: {'id': id});
    } catch (e) {
      print('Error deleting company: $e');
      rethrow; // Re-throw so the UI can handle the error
    }
  }
}
