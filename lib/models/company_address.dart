class CompanyAddress {
  final String id;
  final String companyId;
  final String addressText;
  final String? googleMapLink;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  CompanyAddress({
    required this.id,
    required this.companyId,
    required this.addressText,
    this.googleMapLink,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'company_id': companyId,
    'address_text': addressText,
    'google_map_link': googleMapLink,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory CompanyAddress.fromJson(Map<String, dynamic> json) => CompanyAddress(
    id: json['id'] as String,
    companyId: json['company_id'] as String,
    addressText: json['address_text'] as String,
    googleMapLink: json['google_map_link'] as String?,
    latitude: json['latitude'] as double?,
    longitude: json['longitude'] as double?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  CompanyAddress copyWith({
    String? id,
    String? companyId,
    String? addressText,
    String? googleMapLink,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CompanyAddress(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    addressText: addressText ?? this.addressText,
    googleMapLink: googleMapLink ?? this.googleMapLink,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

