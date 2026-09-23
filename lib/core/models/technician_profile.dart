class TechnicianProfile {
  final String id;
  final String fullName;
  final String email;
  final String licenseNumber;
  final String status;
  final String? statusReason;
  final bool hasPortableScanner;
  final bool isAvailable;
  final bool isEmergencyPool;
  final double rating;
  final int totalReviews;
  final DateTime? phoneVerifiedAt;
  final DateTime createdAt;

  TechnicianProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.licenseNumber,
    required this.status,
    required this.statusReason,
    required this.hasPortableScanner,
    required this.isAvailable,
    required this.isEmergencyPool,
    required this.rating,
    required this.totalReviews,
    required this.phoneVerifiedAt,
    required this.createdAt,
  });

  bool get isActive => status == 'ACTIVE';

  factory TechnicianProfile.fromJson(Map<String, dynamic> json) => TechnicianProfile(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        licenseNumber: json['licenseNumber'] as String,
        status: json['status'] as String,
        statusReason: json['statusReason'] as String?,
        hasPortableScanner: json['hasPortableScanner'] as bool? ?? false,
        isAvailable: json['isAvailable'] as bool? ?? false,
        isEmergencyPool: json['isEmergencyPool'] as bool? ?? false,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        totalReviews: json['totalReviews'] as int? ?? 0,
        phoneVerifiedAt:
            json['phoneVerifiedAt'] != null ? DateTime.parse(json['phoneVerifiedAt'] as String) : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
