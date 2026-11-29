class HomeVisitOffer {
  final String offerId;
  final String requestId;
  final String serviceType;
  final String? ultrasoundArea;
  final String urgency;
  final double? distanceKm;
  final DateTime expiresAt;

  HomeVisitOffer({
    required this.offerId,
    required this.requestId,
    required this.serviceType,
    required this.ultrasoundArea,
    required this.urgency,
    required this.distanceKm,
    required this.expiresAt,
  });

  factory HomeVisitOffer.fromJson(Map<String, dynamic> json) => HomeVisitOffer(
        offerId: json['offerId'] as String,
        requestId: json['requestId'] as String,
        serviceType: json['serviceType'] as String,
        ultrasoundArea: json['ultrasoundArea'] as String?,
        urgency: json['urgency'] as String,
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );
}

class HomeVisitRequest {
  final String id;
  final String serviceType;
  final String? ultrasoundArea;
  final String urgency;
  final String status;
  final String? address;
  final double lat;
  final double lng;
  final DateTime? resultsUploadedAt;
  final DateTime createdAt;

  HomeVisitRequest({
    required this.id,
    required this.serviceType,
    required this.ultrasoundArea,
    required this.urgency,
    required this.status,
    required this.address,
    required this.lat,
    required this.lng,
    required this.resultsUploadedAt,
    required this.createdAt,
  });

  bool get isPast => ['COMPLETED', 'CANCELLED'].contains(status);

  bool get isActive => ['MATCHED', 'EN_ROUTE', 'IN_PROGRESS'].contains(status);

  factory HomeVisitRequest.fromJson(Map<String, dynamic> json) => HomeVisitRequest(
        id: json['id'] as String,
        serviceType: json['serviceType'] as String,
        ultrasoundArea: json['ultrasoundArea'] as String?,
        urgency: json['urgency'] as String,
        status: json['status'] as String,
        address: json['address'] as String?,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        resultsUploadedAt:
            json['resultsUploadedAt'] != null ? DateTime.parse(json['resultsUploadedAt'] as String) : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
