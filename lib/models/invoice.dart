class Invoice {
  final String id;
  final String transactionId;
  final String invoiceNumber;
  final double totalAmount;
  final DateTime dueDate;
  final String status; // 'paid', 'unpaid', 'overdue', 'cancelled'
  final DateTime? paidDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.transactionId,
    required this.invoiceNumber,
    required this.totalAmount,
    required this.dueDate,
    this.status = 'unpaid',
    this.paidDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'transaction_id': transactionId,
      'invoice_number': invoiceNumber,
      'total_amount': totalAmount,
      'due_date': dueDate.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
    if (paidDate != null) map['paid_date'] = paidDate!.toIso8601String();
    if (notes != null && notes!.isNotEmpty) map['notes'] = notes;
    return map;
  }

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'] as String,
    transactionId: json['transaction_id'] as String,
    invoiceNumber: json['invoice_number'] as String,
    totalAmount: (json['total_amount'] as num).toDouble(),
    dueDate: DateTime.parse(json['due_date'] as String),
    status: json['status'] as String? ?? 'unpaid',
    paidDate: json['paid_date'] != null ? DateTime.parse(json['paid_date'] as String) : null,
    notes: json['notes'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Invoice copyWith({
    String? id,
    String? transactionId,
    String? invoiceNumber,
    double? totalAmount,
    DateTime? dueDate,
    String? status,
    DateTime? paidDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Invoice(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    totalAmount: totalAmount ?? this.totalAmount,
    dueDate: dueDate ?? this.dueDate,
    status: status ?? this.status,
    paidDate: paidDate ?? this.paidDate,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  
  // Computed properties
  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue' || (!isPaid && dueDate.isBefore(DateTime.now()));
  bool get isUnpaid => status == 'unpaid' && !isOverdue;
}
