import 'package:terrava/core/network/api_exception.dart';

class NearbyListing {
  const NearbyListing({
    required this.id,
    required this.title,
    this.address,
    this.unitLabel,
    required this.type,
    required this.status,
    required this.distanceMeters,
  });

  final String id;
  final String title;
  final String? address;
  final String? unitLabel;
  final String type;
  final String status;
  final int distanceMeters;

  factory NearbyListing.fromJson(Map<String, dynamic> json) {
    return NearbyListing(
      id: json['id'] as String,
      title: json['title'] as String,
      address: json['address'] as String?,
      unitLabel: json['unitLabel'] as String?,
      type: json['type'] as String,
      status: json['status'] as String,
      distanceMeters: (json['distanceMeters'] as num).round(),
    );
  }

  String get placeLabel {
    final parts = <String>[
      if (unitLabel != null && unitLabel!.trim().isNotEmpty)
        'Unit ${unitLabel!.trim()}',
      if (address != null && address!.trim().isNotEmpty) address!.trim(),
    ];
    if (parts.isEmpty) return 'About ${distanceMeters}m away';
    return '${parts.join(', ')} · ${distanceMeters}m away';
  }
}

class NearbyListingException extends ApiException {
  NearbyListingException({required super.message, required this.nearby})
    : super(statusCode: 409, code: 'NEARBY_LISTING');

  final List<NearbyListing> nearby;
}
