import 'package:latlong2/latlong.dart';
import '../models/trip.dart';
import '../l10n/strings.dart';

/// Textos de partilha de uma rota (semelhante à partilha de trajetos do Google Maps).
class TripShare {
  final Trip trip;
  final String originName;
  final String destName;
  final LatLng origin;
  final LatLng destination;
  final DateTime date;

  TripShare({
    required this.trip,
    required this.originName,
    required this.destName,
    required this.origin,
    required this.destination,
    required this.date,
  });

  S get _s => S.current;

  static String _ll(LatLng p) =>
      '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';

  String get _dep =>
      trip.departureTimeToShow ??
      trip.subTrips.firstOrNull?.departureTimeToShow ??
      '--:--';
  String get _arr =>
      trip.arrivalTimeToShow ??
      trip.subTrips.lastOrNull?.arrivalTimeToShow ??
      '--:--';

  String get _dayText {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;
    if (diff == 0) return _s.shareToday;
    if (diff == 1) return _s.shareTomorrow;
    return _s.shareOnDate(
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}');
  }

  /// Ligação que abre o destino no Google Maps.
  String get destinationLink =>
      'https://www.google.com/maps/search/?api=1&query=${_ll(destination)}';

  /// Ligação que abre o trajeto em transportes públicos no Google Maps.
  String get directionsLink =>
      'https://www.google.com/maps/dir/?api=1&origin=${_ll(origin)}&destination=${_ll(destination)}&travelmode=transit';

  /// Opção 1: só o destino e a hora de chegada.
  String destinationText() => [
        '📍 ${_s.onMyWayTo(destName)}',
        '🕒 ${_s.expectedArrival(_dayText, _arr)}',
        '',
        destinationLink,
      ].join('\n');

  /// Opção 2: rota completa (origem, destino, horários, passos e percurso).
  String fullRouteText() {
    final b = StringBuffer()
      ..writeln('🚏 ${_s.transitRoute(_dayText)}')
      ..writeln()
      ..writeln('🔵 ${_s.departureLabel}: $originName — $_dep')
      ..writeln('🔴 ${_s.arrivalLabel}: $destName — $_arr');
    final extra = [
      if (trip.totalTripDuration != null) '⏱ ${trip.totalTripDuration}',
      trip.changes == 0 ? _s.noTransfers : _s.transfers(trip.changes),
    ];
    b
      ..writeln(extra.join(' · '))
      ..writeln()
      ..writeln(_s.routeSteps);

    var step = 1;
    for (final s in trip.subTrips) {
      final time =
          s.departureTimeToShow != null ? '${s.departureTimeToShow} ' : '';
      if (s.isWalk) {
        final dist = s.distance != null ? ' ${s.distance!.round()} m' : '';
        final to = (s.toName ?? '').isNotEmpty ? _s.toPlace(s.toName!) : '';
        b.writeln('$step. $time🚶 ${_s.walk}$dist$to');
      } else {
        final icon = s.mode == 'SUBWAY' || s.mode == 'TRAM'
            ? '🚇'
            : s.mode == 'RAIL'
                ? '🚆'
                : '🚌';
        final dir =
            (s.headsign ?? '').isNotEmpty ? _s.direction(s.headsign!) : '';
        final stops = s.passings.length > 1
            ? ' · ${_s.stopsCount(s.passings.length - 1)}'
            : '';
        b.writeln('$step. $time$icon ${_s.line(s.lineCode ?? '')}$dir');
        b.writeln('    ${s.fromName ?? '?'} → ${s.toName ?? '?'}$stops');
      }
      step++;
    }
    b
      ..writeln()
      ..writeln('🗺 ${_s.viewOnMap}')
      ..write(directionsLink);
    return b.toString();
  }
}
