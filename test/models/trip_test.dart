import 'package:flutter_test/flutter_test.dart';
import 'package:porto_rotas_demo/models/trip.dart';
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

  test('lê o título de transporte do campo fare', () {
    final f = Fare.tryParse({
      'title': 'Z2',
      'zoneCodes': ['DEMO1', 'DEMO2'],
      'price': 1.4,
      'dayPass': 5.35,
      'monthlyPass': {'code': '3z', 'price': 30},
    })!;
    expect(f.title, 'Z2');
    expect(f.zoneCodes, ['DEMO1', 'DEMO2']);
    expect(f.price, 1.4);
    expect(f.dayPass, 5.35);
    expect(f.monthlyZones, 3);
    expect(f.monthlyPrice, 30);
    expect(Fare.tryParse(null), isNull);
    expect(Fare.tryParse({'price': 1.4}), isNull);
  });
}
