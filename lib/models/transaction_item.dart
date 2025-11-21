class TransactionItem {
  final String id;
  final String transactionId;
  final String itemName;
  final int quantity;
  final String unitType;
  final double pricePerItem;
  final double totalPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionItem({
    required this.id,
    required this.transactionId,
    required this.itemName,
    required this.quantity,
    required this.unitType,
    required this.pricePerItem,
    required this.totalPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaction_id': transactionId,
    'item_name': itemName,
    'quantity': quantity,
    'unit_type': unitType,
    'price_per_item': pricePerItem,
    'total_price': totalPrice,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
    id: json['id'] as String,
    transactionId: json['transaction_id'] as String,
    itemName: json['item_name'] as String,
    quantity: json['quantity'] as int,
    unitType: json['unit_type'] as String,
    pricePerItem: (json['price_per_item'] as num).toDouble(),
    totalPrice: (json['total_price'] as num).toDouble(),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  TransactionItem copyWith({
    String? id,
    String? transactionId,
    String? itemName,
    int? quantity,
    String? unitType,
    double? pricePerItem,
    double? totalPrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TransactionItem(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    itemName: itemName ?? this.itemName,
    quantity: quantity ?? this.quantity,
    unitType: unitType ?? this.unitType,
    pricePerItem: pricePerItem ?? this.pricePerItem,
    totalPrice: totalPrice ?? this.totalPrice,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
