class Invoice {
  final String id;
  final String transactionId;
  final String invoiceNumber;
  final double totalAmount;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.transactionId,
    required this.invoiceNumber,
    required this.totalAmount,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaction_id': transactionId,
    'invoice_number': invoiceNumber,
    'total_amount': totalAmount,
    'due_date': dueDate.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'] as String,
    transactionId: json['transaction_id'] as String,
    invoiceNumber: json['invoice_number'] as String,
    totalAmount: (json['total_amount'] as num).toDouble(),
    dueDate: DateTime.parse(json['due_date'] as String),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Invoice copyWith({
    String? id,
    String? transactionId,
    String? invoiceNumber,
    double? totalAmount,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Invoice(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    totalAmount: totalAmount ?? this.totalAmount,
    dueDate: dueDate ?? this.dueDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
