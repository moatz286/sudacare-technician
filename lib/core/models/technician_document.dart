const requiredDocumentTypes = ['LICENSE', 'DIPLOMA', 'EXPERIENCE_CERTIFICATE'];

class TechnicianDocument {
  final String id;
  final String documentType;
  final String status;
  final DateTime? reviewedAt;
  final String? rejectionReason;
  final DateTime createdAt;

  TechnicianDocument({
    required this.id,
    required this.documentType,
    required this.status,
    required this.reviewedAt,
    required this.rejectionReason,
    required this.createdAt,
  });

  factory TechnicianDocument.fromJson(Map<String, dynamic> json) => TechnicianDocument(
        id: json['id'] as String,
        documentType: json['documentType'] as String,
        status: json['status'] as String,
        reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt'] as String) : null,
        rejectionReason: json['rejectionReason'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
