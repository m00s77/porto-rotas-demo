import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Comandos de câmara do mapa (enquadrar, centrar). Isola o MapController do
/// viewmodel; antes do 1.º desenho do mapa os comandos são ignorados.
class RouteCamera {
  final MapController controller = MapController();

  void fit(List<LatLng> points) {
    try {
      if (points.length >= 2) {
        controller.fitCamera(CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.fromLTRB(40, 70, 40, 40),
          maxZoom: 17,
        ));
      } else if (points.length == 1) {
        controller.move(points.first, 15);
      }
    } catch (_) {/* mapa ainda sem tamanho */}
  }

  void moveTo(LatLng p, {double zoom = 15}) {
    try {
      controller.move(p, zoom);
    } catch (_) {}
  }

  /// Centra em [p] (mesmo zoom) só se estiver fora da área visível.
  void ensureVisible(LatLng p) {
    try {
      final cam = controller.camera;
      if (!cam.visibleBounds.contains(p)) controller.move(p, cam.zoom);
    } catch (_) {}
  }

  void dispose() => controller.dispose();
}
