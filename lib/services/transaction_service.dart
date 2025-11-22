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
      // Get transactions where company is seller or buyer
      final sellerData = await SupabaseService.select(_table, filters: {'seller_company_id': companyId}, orderBy: 'transaction_date', ascending: false);
      final buyerData = await SupabaseService.select(_table, filters: {'buyer_company_id': companyId}, orderBy: 'transaction_date', ascending: false);
      // Also check legacy company_id field
      final legacyData = await SupabaseService.select(_table, filters: {'company_id': companyId}, orderBy: 'transaction_date', ascending: false);
      
      final allIds = <String>{};
      final allTransactions = <CRMTransaction>[];
      
      for (var json in sellerData) {
        if (!allIds.contains(json['id'])) {
          allIds.add(json['id']);
          allTransactions.add(CRMTransaction.fromJson(json));
        }
      }
      for (var json in buyerData) {
        if (!allIds.contains(json['id'])) {
          allIds.add(json['id']);
          allTransactions.add(CRMTransaction.fromJson(json));
        }
      }
      for (var json in legacyData) {
        if (!allIds.contains(json['id'])) {
          allIds.add(json['id']);
          allTransactions.add(CRMTransaction.fromJson(json));
        }
      }
      
      allTransactions.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
      return allTransactions;
    } catch (e) {
      print('Error fetching company transactions: $e');
      return [];
    }
  }

  Future<List<CRMTransaction>> getByBranchId(String branchId) async {
    try {
      final data = await SupabaseService.select(_table, filters: {'branch_id': branchId}, orderBy: 'transaction_date', ascending: false);
      return data.map((json) => CRMTransaction.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching branch transactions: $e');
      return [];
    }
  }

  Future<CRMTransaction?> create(CRMTransaction transaction) async {
    try {
      final json = transaction.toJson();
      print('Creating transaction with data: $json'); // Debug log
      
      // Validate required fields before sending
      if (transaction.sellerCompanyId == null) {
        throw Exception('Seller company ID is required');
      }
      
      // Check constraint: either (customer_id + seller_company_id) OR (seller_company_id + buyer_company_id)
      if (transaction.customerId == null && transaction.buyerCompanyId == null) {
        throw Exception('Either customer or buyer company must be specified');
      }
      if (transaction.customerId != null && transaction.buyerCompanyId != null) {
        throw Exception('Cannot have both customer and buyer company');
      }
      
      // Remove buyer_company_id if the column doesn't exist in the database yet
      // This is a temporary workaround until the migration is run
      final jsonToSend = Map<String, dynamic>.from(json);
      // We'll try with buyer_company_id first, and if it fails, we'll retry without it
      
      try {
        final result = await SupabaseService.insert(_table, jsonToSend);
        if (result.isEmpty) {
          throw Exception('Transaction was created but no data was returned');
        }
        return CRMTransaction.fromJson(result.first);
      } catch (e) {
        // If error is about buyer_company_id column not existing, remove it and retry
        final errorStr = e.toString();
        if (errorStr.contains("buyer_company_id") && errorStr.contains("schema cache")) {
          print('buyer_company_id column not found, removing from payload and retrying...');
          jsonToSend.remove('buyer_company_id');
          // For company-to-company transactions, we need to use company_id as fallback
          if (transaction.buyerCompanyId != null && transaction.customerId == null) {
            // This is a company-to-company transaction but buyer_company_id column doesn't exist
            // We can't save this properly without the migration
            throw Exception(
              'Database migration required: The buyer_company_id column is missing. '
              'Please run the migration script: lib/supabase/migrations/add_buyer_company_to_transactions.sql'
            );
          }
          final result = await SupabaseService.insert(_table, jsonToSend);
          if (result.isEmpty) {
            throw Exception('Transaction was created but no data was returned');
          }
          return CRMTransaction.fromJson(result.first);
        }
        rethrow;
      }
    } catch (e) {
      print('Error creating transaction: $e');
      // Extract meaningful error message
      String errorMsg = e.toString();
      if (errorMsg.contains('PostgrestException')) {
        // Try to extract the actual database error
        final match = RegExp(r'message: (.+?)(?:,|$)').firstMatch(errorMsg);
        if (match != null) {
          errorMsg = match.group(1) ?? errorMsg;
        }
      }
      throw Exception(errorMsg);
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
