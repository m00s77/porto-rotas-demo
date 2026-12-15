import '../models/trip.dart';
import '../l10n/strings.dart';

/// Regras dos transportes escolhidos nas Opções.
///  - "A pé" desligado: tirar rotas só a pé (ligações e transbordos a pé dentro
///    de rotas de transporte mantêm-se); no máximo [max] rotas.
///  - Só "A pé": apenas rotas a pé.
List<Trip> filterTripsByModes(List<Trip> trips, Set<String> modes,
    {int max = 5}) {
  bool walkOnly(Trip t) => t.subTrips.every((s) => s.isWalk);
  if (modes.isEmpty) return trips;
  if (!modes.contains('WALK')) {
    return trips.where((t) => !walkOnly(t)).take(max).toList();
  }
  if (modes.length == 1) return trips.where(walkOnly).toList();
  return trips;
}

/// Mensagem quando o filtro deixa a lista vazia.
String emptyAfterFilterMessage(Set<String> modes) =>
    modes.contains('WALK') ? S.current.emptyWalkOnly : S.current.emptyTransit;
