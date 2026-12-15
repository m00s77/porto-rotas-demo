import 'package:flutter_test/flutter_test.dart';
import '../support.dart';

void main() {
  final trips = fixtureTrips();

  test('lê as 5 rotas do exemplo', () {
    expect(trips, hasLength(5));
    expect(trips.first.subTrips.every((s) => s.isWalk), isTrue,
        reason: '1.ª rota é só a pé');
  });

  test(
      'tempo real: atraso, hora prevista, destino da linha e código da paragem',
      () {
    final bus = trips[2].subTrips[1];
    expect(bus.lineCode, 'D42');
    expect(bus.realTime, isTrue);
    expect(bus.delayMinutes, 26); // 1579 s
    expect(bus.scheduledIfChanged, '17:55');
    expect(bus.departureTimeToShow, '18:21');
    expect(bus.headsign, 'ESTAÇÃO SUL*');
    expect(bus.provider, 'Demo Bus');
    expect(bus.passings.first.label, 'ROSEIRAL (ROSA1)');
  });

  test('sem tempo real não há hora prevista alterada', () {
    final other = trips[1].subTrips[1];
    expect(other.realTime, isFalse);
    expect(other.scheduledIfChanged, isNull);
    expect(other.delayMinutes, 0);
  });

  test('cor da linha vem de "rgb(r,g,b)"', () {
    final bus = trips[2].subTrips[1];
    expect(bus.lineColor.toARGB32(), 0xFFFF7900);
  });
}
