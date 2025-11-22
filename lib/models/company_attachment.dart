class CompanyAttachment {
  final String id;
  final String ownerId;
  final String fileName;
  final String fileUrl;
  final String storagePath;
  final String mimeType;
  final DateTime uploadedAt;
  final String uploadedBy;

  CompanyAttachment({
    required this.id,
    required this.ownerId,
    required this.fileName,
    required this.fileUrl,
    required this.storagePath,
    required this.mimeType,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'file_name': fileName,
    'file_url': fileUrl,
    'storage_path': storagePath,
    'mime_type': mimeType,
    'uploaded_at': uploadedAt.toIso8601String(),
    'uploaded_by': uploadedBy,
  };

  factory CompanyAttachment.fromJson(Map<String, dynamic> json) => CompanyAttachment(
    id: json['id'] as String,
    ownerId: json['owner_id'] as String,
    fileName: json['file_name'] as String,
    fileUrl: json['file_url'] as String,
    storagePath: json['storage_path'] as String,
    mimeType: json['mime_type'] as String,
    uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    uploadedBy: json['uploaded_by'] as String,
  );

  CompanyAttachment copyWith({
    String? id,
    String? ownerId,
    String? fileName,
    String? fileUrl,
    String? storagePath,
    String? mimeType,
    DateTime? uploadedAt,
    String? uploadedBy,
  }) => CompanyAttachment(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    fileName: fileName ?? this.fileName,
    fileUrl: fileUrl ?? this.fileUrl,
    storagePath: storagePath ?? this.storagePath,
    mimeType: mimeType ?? this.mimeType,
    uploadedAt: uploadedAt ?? this.uploadedAt,
    uploadedBy: uploadedBy ?? this.uploadedBy,
  );
}