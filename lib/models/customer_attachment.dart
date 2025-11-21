class CustomerAttachment {
  final String id;
  final String customerId;
  final String fileName;
  final String fileUrl;
  final DateTime uploadedAt;

  CustomerAttachment({
    required this.id,
    required this.customerId,
    required this.fileName,
    required this.fileUrl,
    required this.uploadedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'file_name': fileName,
    'file_url': fileUrl,
    'uploaded_at': uploadedAt.toIso8601String(),
  };

  factory CustomerAttachment.fromJson(Map<String, dynamic> json) => CustomerAttachment(
    id: json['id'] as String,
    customerId: json['customer_id'] as String,
    fileName: json['file_name'] as String,
    fileUrl: json['file_url'] as String,
    uploadedAt: DateTime.parse(json['uploaded_at'] as String),
  );

  CustomerAttachment copyWith({
    String? id,
    String? customerId,
    String? fileName,
    String? fileUrl,
    DateTime? uploadedAt,
  }) => CustomerAttachment(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    fileName: fileName ?? this.fileName,
    fileUrl: fileUrl ?? this.fileUrl,
    uploadedAt: uploadedAt ?? this.uploadedAt,
  );
}
