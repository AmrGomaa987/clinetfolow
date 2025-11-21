class BankAccount {
  final String id;
  final String? customerId;
  final String? companyId;
  final String bankName;
  final String accountNumber;
  final String accountHolderType;
  final DateTime createdAt;
  final DateTime updatedAt;

  BankAccount({
    required this.id,
    this.customerId,
    this.companyId,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderType,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'company_id': companyId,
    'bank_name': bankName,
    'account_number': accountNumber,
    'account_holder_type': accountHolderType,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
    id: json['id'] as String,
    customerId: json['customer_id'] as String?,
    companyId: json['company_id'] as String?,
    bankName: json['bank_name'] as String,
    accountNumber: json['account_number'] as String,
    accountHolderType: json['account_holder_type'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  BankAccount copyWith({
    String? id,
    String? customerId,
    String? companyId,
    String? bankName,
    String? accountNumber,
    String? accountHolderType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BankAccount(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    companyId: companyId ?? this.companyId,
    bankName: bankName ?? this.bankName,
    accountNumber: accountNumber ?? this.accountNumber,
    accountHolderType: accountHolderType ?? this.accountHolderType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
