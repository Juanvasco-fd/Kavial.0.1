import 'dart:async';
import 'package:location/location.dart';

class LocationService {
  final Location _location = Location();
  StreamSubscription<LocationData>? _sub;
  Future<bool> requestPermission() async {
    final granted = await _location.requestPermission();
    return granted == PermissionStatus.granted;
  }

  Future<bool> enableService() async {
    bool enabled = await _location.serviceEnabled();
    if (!enabled) enabled = await _location.requestService();
    return enabled;
  }

  Stream<LocationData> onLocationChanged() {
    _location.changeSettings(interval: 1000, distanceFilter: 5);
    return _location.onLocationChanged;
  }

  void dispose() {
    _sub?.cancel();
  }
}
