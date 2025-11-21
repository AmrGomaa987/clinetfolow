class BranchAddress {
  final String id;
  final String branchId;
  final String addressText;
  final String? googleMapLink;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  BranchAddress({
    required this.id,
    required this.branchId,
    required this.addressText,
    this.googleMapLink,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'branch_id': branchId,
    'address_text': addressText,
    'google_map_link': googleMapLink,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory BranchAddress.fromJson(Map<String, dynamic> json) => BranchAddress(
    id: json['id'] as String,
    branchId: json['branch_id'] as String,
    addressText: json['address_text'] as String,
    googleMapLink: json['google_map_link'] as String?,
    latitude: json['latitude'] as double?,
    longitude: json['longitude'] as double?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  BranchAddress copyWith({
    String? id,
    String? branchId,
    String? addressText,
    String? googleMapLink,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BranchAddress(
    id: id ?? this.id,
    branchId: branchId ?? this.branchId,
    addressText: addressText ?? this.addressText,
    googleMapLink: googleMapLink ?? this.googleMapLink,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
