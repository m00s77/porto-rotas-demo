import 'package:porto_rotas_demo/core/result.dart';
import 'package:porto_rotas_demo/data/demo_trip_repository.dart';
import 'package:porto_rotas_demo/data/trip_repository.dart';
import 'package:porto_rotas_demo/domain/departure.dart';
import 'package:porto_rotas_demo/models/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final repo = DemoTripRepository(latency: Duration.zero);
  final when = DateTime(2026, 12, 15, 9, 30);
  const trindade = LatLng(41.1527, -8.6093);
  const matosinhos = LatLng(41.1792, -8.6863);

  TripQuery q(LatLng a, LatLng b, [AppPreferences p = const AppPreferences()]) =>
      TripQuery(origin: a, destination: b, dateTime: when, prefs: p);

  test('pesquisa ignora acentos e maiúsculas', () async {
    final r = await repo.searchPlaces('sao bento') as Ok;
    expect(r.value.first.name, 'São Bento');
    expect(await repo.searchPlaces('x'), isA<Ok>());
  });

  test('gera rotas coerentes e estáveis', () async {
    final a = (await repo.planTrip(q(trindade, matosinhos)) as Ok).value;
    final b = (await repo.planTrip(q(trindade, matosinhos)) as Ok).value;
    expect(a, isNotEmpty);
    expect(a.map((t) => t.departureTimeToShow),
        b.map((t) => t.departureTimeToShow));
    for (final t in a) {
      expect(t.subTrips, isNotEmpty);
      expect(t.totalTripDuration, matches(RegExp(r'^(\d+h)?\d+min$')));
      for (final s in t.subTrips) {
        expect(s.breakpoints.length, greaterThan(1));
        expect(s.departureTimeToShow, matches(RegExp(r'^\d\d:\d\d$')));
        if (!s.isWalk) {
          expect(s.lineCode, isNotNull);
          expect(s.passings.length, greaterThan(2));
          final dep = legDeparture(s, when)!;
          expect(dep.isAfter(when.subtract(const Duration(minutes: 2))), isTrue);
        }
      }
    }
  });

  test('respeita os transportes escolhidos', () async {
    final onlyMetro = (await repo.planTrip(q(trindade, matosinhos,
            const AppPreferences(modes: {'SUBWAY'}))) as Ok)
        .value;
    for (final t in onlyMetro) {
      expect(t.subTrips.where((s) => !s.isWalk).map((s) => s.mode),
          everyElement('SUBWAY'));
    }
  });
}
