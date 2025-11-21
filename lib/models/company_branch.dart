class CompanyBranch {
  final String id;
  final String companyId;
  final String name;
  final String representativeId;
  final DateTime createdAt;
  final DateTime updatedAt;

  CompanyBranch({
    required this.id,
    required this.companyId,
    required this.name,
    required this.representativeId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'company_id': companyId,
    'name': name,
    'representative_id': representativeId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory CompanyBranch.fromJson(Map<String, dynamic> json) => CompanyBranch(
    id: json['id'] as String,
    companyId: json['company_id'] as String,
    name: json['name'] as String,
    representativeId: json['representative_id'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  CompanyBranch copyWith({
    String? id,
    String? companyId,
    String? name,
    String? representativeId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CompanyBranch(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    name: name ?? this.name,
    representativeId: representativeId ?? this.representativeId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
