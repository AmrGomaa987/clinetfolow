class CustomerAddress {
  final String id;
  final String customerId;
  final String addressText;
  final String? googleMapLink;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerAddress({
    required this.id,
    required this.customerId,
    required this.addressText,
    this.googleMapLink,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'address_text': addressText,
    'google_map_link': googleMapLink,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory CustomerAddress.fromJson(Map<String, dynamic> json) => CustomerAddress(
    id: json['id'] as String,
    customerId: json['customer_id'] as String,
    addressText: json['address_text'] as String,
    googleMapLink: json['google_map_link'] as String?,
    latitude: json['latitude'] as double?,
    longitude: json['longitude'] as double?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  CustomerAddress copyWith({
    String? id,
    String? customerId,
    String? addressText,
    String? googleMapLink,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CustomerAddress(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    addressText: addressText ?? this.addressText,
    googleMapLink: googleMapLink ?? this.googleMapLink,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
