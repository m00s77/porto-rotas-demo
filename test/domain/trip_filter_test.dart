import 'package:porto_rotas_demo/domain/trip_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support.dart';

void main() {
  final trips = fixtureTrips(); // 1 só a pé + 4 com autocarro

  test('com "A pé" e transportes: mantém todas', () {
    expect(filterTripsByModes(trips, {'WALK', 'TRANSIT'}), hasLength(5));
  });

  test('sem "A pé": tira a rota só a pé, mas mantém os troços a pé das outras',
      () {
    final r = filterTripsByModes(trips, {'TRANSIT'});
    expect(r, hasLength(4));
    expect(r.every((t) => t.subTrips.any((s) => !s.isWalk)), isTrue);
    expect(r.first.subTrips.first.isWalk, isTrue,
        reason: 'ligação a pé até à paragem continua');
  });

  test('sem "A pé": no máximo 5 rotas', () {
    expect(filterTripsByModes([...trips, ...trips], {'BUS'}), hasLength(5));
  });

  test('só "A pé": apenas a rota a pé', () {
    final r = filterTripsByModes(trips, {'WALK'});
    expect(r, hasLength(1));
    expect(r.single.subTrips.every((s) => s.isWalk), isTrue);
  });

  test('mensagem quando o filtro esvazia a lista', () {
    expect(emptyAfterFilterMessage({'BUS'}), contains('Ative "A pé"'));
    expect(emptyAfterFilterMessage({'WALK'}), contains('só a pé'));
  });
}
