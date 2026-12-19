import 'package:porto_rotas_demo/l10n/strings_pt.dart';
import 'package:porto_rotas_demo/l10n/strings.dart';
import 'package:porto_rotas_demo/models/trip.dart';
import 'package:porto_rotas_demo/widgets/trip_detail_timeline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

Map<String, dynamic> _stop(String name, double lat, [String code = '']) =>
    {'name': name, 'stopCode': code, 'x': lat, 'y': -8.6};

Map<String, dynamic> _walk(Map<String, dynamic> a, Map<String, dynamic> b) => {
      'isWalking': true,
      'distance': 200,
      'passings': [a, b]
    };

Map<String, dynamic> _ride(String line, Map<String, dynamic> a,
        Map<String, dynamic> b, String arrival) =>
    {
      'mode': 'BUS',
      'lineCode': line,
      'headsign': 'Sentido $line',
      'arrivalTimeToShow': arrival,
      'passings': [a, _stop('Meio $line', 41.5), b]
    };

Future<List<(LatLng, LatLng)>> _pump(WidgetTester tester, Trip trip) async {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final nav = <(LatLng, LatLng)>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: TripDetailTimeline(
        trip: trip,
        tripIndex: 0,
        expandedStops: const {},
        onToggleStops: (_) {},
        onBack: () {},
        highlighted: null,
        onStopTap: (_) {},
        onWalkNavigate: (a, b) => nav.add((a, b)),
      ),
    ),
  ));
  return nav;
}

void main() {
  const s = SPt();
  setUp(() => S.current = s);

  testWidgets('exemplo: origem, paragem de saída e destino',
      (tester) async {
    await _pump(tester, fixtureTrips()[2]);
    expect(find.text(s.origin), findsOneWidget);
    expect(find.text('SALGUEIRAL'), findsOneWidget);
    expect(find.text(s.destination), findsOneWidget);
    expect(find.text(s.stop), findsNothing);
  });

  testWidgets('transbordo a pé tem navegação até à paragem', (tester) async {
    final o = _stop('', 41.1), a = _stop('A', 41.2), b = _stop('B', 41.3);
    final c = _stop('C', 41.4), d = _stop('D', 41.6), e = _stop('', 41.7);
    final nav = await _pump(
        tester,
        Trip.fromJson({
          'subTrips': [
            _walk(o, a),
            _ride('1', a, b, '10:10'),
            _walk(b, c),
            _ride('2', c, d, '10:30'),
            _walk(d, e),
          ]
        }, fixtureDate));
    for (final n in ['A', 'B', 'C', 'D']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text(s.walkNavToStop), findsNWidgets(2));
    expect(find.text(s.walkNavToDest), findsOneWidget);
    await tester.tap(find.text(s.walkNavToStop).last);
    expect(nav, [(const LatLng(41.3, -8.6), const LatLng(41.4, -8.6))]);
  });

  testWidgets('transbordo sem troço a pé mostra a paragem de saída',
      (tester) async {
    final a = _stop('A', 41.2), b = _stop('B', 41.3, 'B1');
    final b2 = _stop('B', 41.31, 'B2'), d = _stop('D', 41.6);
    await _pump(
        tester,
        Trip.fromJson({
          'subTrips': [_ride('1', a, b, '10:10'), _ride('2', b2, d, '10:30')]
        }, fixtureDate));
    expect(find.text('B (B1)'), findsOneWidget);
    expect(find.text('10:10'), findsOneWidget);
    expect(find.text('B (B2)'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
  });
}
