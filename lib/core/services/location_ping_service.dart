import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../api/technician_profile_api.dart';

const _pingInterval = Duration(seconds: 25);

/// Pings the technician's current location to the backend on a timer —
/// only while actually running (see the plan's "Live tracking & ETA"
/// section: this runs while a visit is EN_ROUTE, not continuously, to
/// bound battery/data cost). [start]/[stop] are idempotent.
class LocationPingService {
  LocationPingService._();
  static final LocationPingService instance = LocationPingService._();

  final _api = TechnicianProfileApi();
  Timer? _timer;

  void start() {
    if (_timer != null) return;
    _pingOnce();
    _timer = Timer.periodic(_pingInterval, (_) => _pingOnce());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _pingOnce() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition();
      await _api.updateLocation(position.latitude, position.longitude);
    } catch (_) {
      // Best-effort — a missed ping just means a slightly stale ETA for
      // the patient until the next tick.
    }
  }
}
