class CRMTransaction {
  final String id;
  final String? customerId; // Optional - for backward compatibility
  final String? sellerCompanyId; // Seller company
  final String? buyerCompanyId; // Buyer company
  final String? branchId; // Optional branch
  final DateTime transactionDate;
  final String paymentType;
  final double depositAmount;
  final double installmentPerMonth;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  CRMTransaction({
    required this.id,
    this.customerId,
    this.sellerCompanyId,
    this.buyerCompanyId,
    this.branchId,
    required this.transactionDate,
    required this.paymentType,
    required this.depositAmount,
    required this.installmentPerMonth,
    required this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  // Legacy getter for backward compatibility
  String? get companyId => sellerCompanyId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'transaction_date': transactionDate.toIso8601String(),
      'payment_type': paymentType,
      'deposit_amount': depositAmount,
      'installment_per_month': installmentPerMonth,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
    
    // Always include seller_company_id (required by constraint)
    if (sellerCompanyId != null) {
      map['seller_company_id'] = sellerCompanyId;
      map['company_id'] = sellerCompanyId; // Legacy support
    }
    
    // Include customer_id or buyer_company_id based on transaction type
    if (customerId != null) {
      map['customer_id'] = customerId;
    }
    if (buyerCompanyId != null) {
      map['buyer_company_id'] = buyerCompanyId;
    }
    
    // Branch is optional
    if (branchId != null) {
      map['branch_id'] = branchId;
    }
    
    return map;
  }

  factory CRMTransaction.fromJson(Map<String, dynamic> json) => CRMTransaction(
    id: json['id'] as String,
    customerId: json['customer_id'] as String?,
    sellerCompanyId: json['seller_company_id'] as String? ?? json['company_id'] as String?,
    buyerCompanyId: json['buyer_company_id'] as String?,
    branchId: json['branch_id'] as String?,
    transactionDate: DateTime.parse(json['transaction_date'] as String),
    paymentType: json['payment_type'] as String,
    depositAmount: (json['deposit_amount'] as num).toDouble(),
    installmentPerMonth: (json['installment_per_month'] as num).toDouble(),
    totalAmount: (json['total_amount'] as num).toDouble(),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  CRMTransaction copyWith({
    String? id,
    String? customerId,
    String? sellerCompanyId,
    String? buyerCompanyId,
    String? branchId,
    DateTime? transactionDate,
    String? paymentType,
    double? depositAmount,
    double? installmentPerMonth,
    double? totalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CRMTransaction(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    sellerCompanyId: sellerCompanyId ?? this.sellerCompanyId,
    buyerCompanyId: buyerCompanyId ?? this.buyerCompanyId,
    branchId: branchId ?? this.branchId,
    transactionDate: transactionDate ?? this.transactionDate,
    paymentType: paymentType ?? this.paymentType,
    depositAmount: depositAmount ?? this.depositAmount,
    installmentPerMonth: installmentPerMonth ?? this.installmentPerMonth,
    totalAmount: totalAmount ?? this.totalAmount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
