class Company {
  final String id;
  final String name;
  final String companyType;
  final String description;
  final String? managerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Company({
    required this.id,
    required this.name,
    required this.companyType,
    required this.description,
    this.managerId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'name': name,
      'company_type': companyType,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
    if (managerId != null && managerId!.isNotEmpty) {
      map['manager_id'] = managerId;
    }
    return map;
  }

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'] as String,
    name: json['name'] as String,
    companyType: json['company_type'] as String,
    description: json['description'] as String,
    managerId: json['manager_id'] == null ? null : json['manager_id'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Company copyWith({
    String? id,
    String? name,
    String? companyType,
    String? description,
    String? managerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Company(
    id: id ?? this.id,
    name: name ?? this.name,
    companyType: companyType ?? this.companyType,
    description: description ?? this.description,
    managerId: managerId ?? this.managerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
