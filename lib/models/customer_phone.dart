class CustomerPhone {
  final String id;
  final String customerId;
  final String phoneNumber;
  final String phoneType;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerPhone({
    required this.id,
    required this.customerId,
    required this.phoneNumber,
    required this.phoneType,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'phone_number': phoneNumber,
    'phone_type': phoneType,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory CustomerPhone.fromJson(Map<String, dynamic> json) => CustomerPhone(
    id: json['id'] as String,
    customerId: json['customer_id'] as String,
    phoneNumber: json['phone_number'] as String,
    phoneType: json['phone_type'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  CustomerPhone copyWith({
    String? id,
    String? customerId,
    String? phoneNumber,
    String? phoneType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CustomerPhone(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    phoneType: phoneType ?? this.phoneType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
