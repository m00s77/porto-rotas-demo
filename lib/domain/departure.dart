import '../models/trip.dart';
import '../l10n/strings.dart';

/// Primeiro troço em veículo (ignora o início a pé).
SubTrip? firstVehicleLeg(Trip trip) =>
    trip.subTrips.where((s) => !s.isWalk).firstOrNull;

/// Hora de partida ("HH:mm") de [leg] como DateTime, no dia da pesquisa.
DateTime? legDeparture(SubTrip leg, DateTime queryDate) {
  final m =
      RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(leg.departureTimeToShow ?? '');
  if (m == null) return null;
  var dt = DateTime(queryDate.year, queryDate.month, queryDate.day,
      int.parse(m.group(1)!), int.parse(m.group(2)!));
  // Viagens que passam a meia-noite (ex.: pesquisa às 23:50, partida às 00:10).
  if (dt.isBefore(queryDate.subtract(const Duration(hours: 6)))) {
    dt = dt.add(const Duration(days: 1));
  }
  return dt;
}

/// "Faltam 7 min para" / "Falta 1 min para" / "Faltam 1 h 05 min para" / "A partir agora".
String countdownText(Duration d) =>
    S.current.countdown((d.inSeconds / 60).ceil());

/// Identifica o mesmo veículo entre pesquisas (modo, linha, paragem e hora
/// prevista no horário, que não muda com os atrasos em tempo real).
String vehicleKey(SubTrip leg) => [
      leg.mode,
      leg.lineCode ?? '',
      leg.fromName ?? '',
      leg.scheduledDepartureTimeToShow ?? leg.departureTimeToShow ?? '',
    ].join('|');
