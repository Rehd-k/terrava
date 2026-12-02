import 'package:geolocator/geolocator.dart';

const presenceMaxDistanceM = 150.0;
const presenceMaxAccuracyM = 75.0;

class PresenceAttestation {
  const PresenceAttestation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.capturedAt,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime capturedAt;

  Map<String, dynamic> toJson() => {
    'presenceLatitude': latitude,
    'presenceLongitude': longitude,
    'presenceAccuracyMeters': accuracyMeters,
    'presenceCapturedAt': capturedAt.toUtc().toIso8601String(),
  };
}

String? presenceError({
  required double propertyLat,
  required double propertyLng,
  required double deviceLat,
  required double deviceLng,
  required double accuracyMeters,
}) {
  if (accuracyMeters > presenceMaxAccuracyM) {
    return 'GPS accuracy is too low (${accuracyMeters.round()}m). Move outdoors near the property.';
  }

  final distance = Geolocator.distanceBetween(
    propertyLat,
    propertyLng,
    deviceLat,
    deviceLng,
  );

  if (distance > presenceMaxDistanceM) {
    return 'You must be at the property to continue (about ${distance.round()}m away).';
  }

  return null;
}

Future<PresenceAttestation?> capturePresenceAttestation() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return null;

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return null;
  }

  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );

  return PresenceAttestation(
    latitude: position.latitude,
    longitude: position.longitude,
    accuracyMeters: position.accuracy,
    capturedAt: position.timestamp,
  );
}
