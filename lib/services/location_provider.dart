import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationStatus { ok, serviceOff, denied }

/// Posição do dispositivo (interface: o viewmodel não depende do Geolocator).
abstract interface class LocationProvider {
  Future<LocationStatus> ensurePermission();
  Future<LatLng?> lastKnown();
  Future<LatLng> current();
}

class GeolocatorLocationProvider implements LocationProvider {
  const GeolocatorLocationProvider();

  @override
  Future<LocationStatus> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceOff;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return (perm == LocationPermission.denied ||
            perm == LocationPermission.deniedForever)
        ? LocationStatus.denied
        : LocationStatus.ok;
  }

  @override
  Future<LatLng?> lastKnown() async {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : LatLng(p.latitude, p.longitude);
  }

  @override
  Future<LatLng> current() async {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
    );
    return LatLng(p.latitude, p.longitude);
  }
}
