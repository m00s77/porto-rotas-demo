import 'package:porto_rotas_demo/domain/departure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porto_rotas_demo/models/trip.dart';
import '../support.dart';

void main() {
  group('countdownText', () {
    test('textos', () {
      expect(countdownText(const Duration(seconds: -30)), 'A partir agora');
      expect(countdownText(const Duration(seconds: 45)), 'Falta 1 min para');
      expect(countdownText(const Duration(minutes: 7)), 'Faltam 7 min para');
      expect(
          countdownText(const Duration(minutes: 65)), 'Faltam 1 h 05 min para');
      expect(countdownText(const Duration(minutes: 120)), 'Faltam 2 h para');
    });
  });

  test('1.º veículo ignora o início a pé', () {
    final leg = firstVehicleLeg(fixtureTrips()[2])!;
    expect(leg.lineCode, 'D42');
    expect(legDeparture(leg, fixtureDate), DateTime(2026, 12, 14, 18, 21));
  });

  test('rota só a pé não tem veículo', () {
    expect(firstVehicleLeg(fixtureTrips()[0]), isNull);
  });

  test('partida depois da meia-noite conta para o dia seguinte', () {
    final leg =
        SubTrip.fromJson({'mode': 'BUS', 'departureTimeToShow': '00:10'});
    expect(legDeparture(leg, DateTime(2026, 12, 14, 23, 50)),
        DateTime(2026, 12, 15, 0, 10));
    // Partida pouco antes da hora pesquisada (já passou) fica no mesmo dia.
    expect(legDeparture(leg, DateTime(2026, 12, 15, 0, 20)),
        DateTime(2026, 12, 15, 0, 10));
  });
}
