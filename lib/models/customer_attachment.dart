class CustomerAttachment {
  final String id;
  final String customerId; // Changed from ownerId to match database
  final String fileName;
  final String fileUrl;
  final String? storagePath; // May not exist in database
  final String? mimeType; // May not exist in database
  final DateTime uploadedAt;
  final String? uploadedBy; // May not exist in database

  CustomerAttachment({
    required this.id,
    required this.customerId,
    required this.fileName,
    required this.fileUrl,
    this.storagePath,
    this.mimeType,
    required this.uploadedAt,
    this.uploadedBy,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'customer_id': customerId,
      'file_name': fileName,
      'file_url': fileUrl,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
    if (storagePath != null) map['storage_path'] = storagePath;
    if (mimeType != null) map['mime_type'] = mimeType;
    if (uploadedBy != null) map['uploaded_by'] = uploadedBy;
    return map;
  }

  factory CustomerAttachment.fromJson(Map<String, dynamic> json) => CustomerAttachment(
    id: json['id'] as String,
    customerId: json['customer_id'] as String? ?? json['owner_id'] as String? ?? '', // Support both for migration
    fileName: json['file_name'] as String,
    fileUrl: json['file_url'] as String,
    storagePath: json['storage_path'] as String?,
    mimeType: json['mime_type'] as String?,
    uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    uploadedBy: json['uploaded_by'] as String?,
  );

  CustomerAttachment copyWith({
    String? id,
    String? customerId,
    String? fileName,
    String? fileUrl,
    String? storagePath,
    String? mimeType,
    DateTime? uploadedAt,
    String? uploadedBy,
  }) => CustomerAttachment(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    fileName: fileName ?? this.fileName,
    fileUrl: fileUrl ?? this.fileUrl,
    storagePath: storagePath ?? this.storagePath,
    mimeType: mimeType ?? this.mimeType,
    uploadedAt: uploadedAt ?? this.uploadedAt,
    uploadedBy: uploadedBy ?? this.uploadedBy,
  );
}
