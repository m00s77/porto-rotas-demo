import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import '../core/result.dart';
import '../l10n/strings.dart';
import '../models/place.dart';
import '../models/trip.dart';
import 'trip_repository.dart';

/// [TripRepository] de demonstração: sem rede nem API externa.
///
/// Os locais são pontos conhecidos do Porto (nomes e coordenadas públicas);
/// as linhas, horários, operadores e tempo real são FICTÍCIOS e gerados na
/// hora a partir da origem, do destino e da hora pedida (sempre iguais para o
/// mesmo pedido). Serve para mostrar a app (portfólio) sem dados privados.
class DemoTripRepository implements TripRepository {
  /// Atraso simulado da "rede", para se verem os estados de carregamento.
  final Duration latency;

  DemoTripRepository({this.latency = const Duration(milliseconds: 450)});

  static const _busProvider = 'Demo Bus';
  static const _metroProvider = 'Demo Metro';
  static const _trainProvider = 'Demo Rail';

  /// Locais pesquisáveis (paragens e pontos de interesse).
  static final List<Place> places = [
    for (final (name, lat, lon, type) in _rawPlaces)
      Place(
        id: 'demo-${_slug(name)}',
        name: name,
        operator: type == 'stop' ? 'Demo' : null,
        lat: lat,
        lon: lon,
        type: type,
      ),
  ];

  static const _rawPlaces = <(String, double, double, String)>[
    ('Aliados', 41.1486, -8.6110, 'stop'),
    ('Trindade', 41.1527, -8.6093, 'stop'),
    ('São Bento', 41.1456, -8.6107, 'stop'),
    ('Bolhão', 41.1497, -8.6064, 'stop'),
    ('Campanhã', 41.1488, -8.5855, 'stop'),
    ('Casa da Música', 41.1588, -8.6307, 'stop'),
    ('Boavista', 41.1577, -8.6293, 'stop'),
    ('Marquês', 41.1606, -8.6043, 'stop'),
    ('Hospital de São João', 41.1817, -8.6017, 'stop'),
    ('Pólo Universitário', 41.1772, -8.6005, 'stop'),
    ('Matosinhos Sul', 41.1792, -8.6863, 'stop'),
    ('Senhor de Matosinhos', 41.1858, -8.6911, 'stop'),
    ('Foz do Douro', 41.1510, -8.6752, 'stop'),
    ('Castelo do Queijo', 41.1676, -8.6898, 'stop'),
    ('Ribeira', 41.1406, -8.6131, 'stop'),
    ('Jardim do Morro', 41.1372, -8.6094, 'stop'),
    ('Gaia - General Torres', 41.1301, -8.6066, 'stop'),
    ('Santo Ovídio', 41.1167, -8.6067, 'stop'),
    ('Dragão', 41.1617, -8.5836, 'stop'),
    ('Aeroporto', 41.2370, -8.6700, 'stop'),
    ('Maia', 41.2357, -8.6199, 'stop'),
    ('Gondomar', 41.1440, -8.5323, 'stop'),
    ('Avenida da Boavista', 41.1621, -8.6560, 'poi'),
    ('Palácio de Cristal', 41.1477, -8.6255, 'poi'),
    ('Torre dos Clérigos', 41.1458, -8.6146, 'poi'),
    ('Livraria Lello', 41.1469, -8.6149, 'poi'),
    ('Parque da Cidade', 41.1690, -8.6780, 'poi'),
    ('Serralves', 41.1597, -8.6597, 'poi'),
    ('Mercado do Bolhão', 41.1495, -8.6059, 'poi'),
    ('Estádio do Dragão', 41.1617, -8.5838, 'poi'),
  ];

  static final _stops = places.where((p) => p.isStop).toList();

  @override
  Future<Result<List<Place>>> searchPlaces(String query) async {
    final q = _fold(query.trim());
    if (q.length < 2) return const Ok([]);
    await Future<void>.delayed(latency ~/ 2);
    final hits = places.where((p) => _fold(p.name).contains(q)).toList()
      // Os que começam pelo texto primeiro; depois paragens antes de locais.
      ..sort((a, b) {
        final sa = _fold(a.name).startsWith(q) ? 0 : 1;
        final sb = _fold(b.name).startsWith(q) ? 0 : 1;
        if (sa != sb) return sa - sb;
        if (a.isStop != b.isStop) return a.isStop ? -1 : 1;
        return a.name.compareTo(b.name);
      });
    return Ok(hits.take(10).toList());
  }

  @override
  Future<Result<List<Trip>>> planTrip(TripQuery query) async {
    await Future<void>.delayed(latency);
    final from = query.origin;
    final to = query.destination;
    final meters = _distance(from, to);
    if (meters < 50) return const Ok([]);

    // Mesma pesquisa -> mesmos resultados.
    final seed = Object.hash(
        (from.latitude * 1e4).round(),
        (from.longitude * 1e4).round(),
        (to.latitude * 1e4).round(),
        (to.longitude * 1e4).round(),
        query.dateTime.day,
        query.dateTime.hour);
    final rnd = math.Random(seed);
    final modes = query.prefs.modes.difference({'WALK'});
    final allTransit = modes.isEmpty || modes.contains('TRANSIT');
    bool allows(String m) => allTransit || modes.contains(m);

    final plans = <_Plan>[];
    if (meters < 3000) plans.add(_Plan.walk);
    if (meters > 600) {
      if (allows('BUS')) plans.addAll([_Plan.bus, _Plan.bus]);
      if (allows('SUBWAY') && meters > 1500) plans.add(_Plan.metro);
      if (allows('BUS') && allows('SUBWAY') && meters > 3500) {
        plans.add(_Plan.metroBus);
      }
      if (allows('RAIL') && meters > 6000) plans.add(_Plan.rail);
    }

    final trips = <Trip>[];
    var offset = 2 + rnd.nextInt(5); // minutos até à 1.ª partida
    for (final (i, plan) in plans.indexed) {
      trips.add(_build(plan, i, from, to, query, offset, rnd));
      offset += 6 + rnd.nextInt(9);
    }
    if (query.prefs.optimize == 'leastwalking') {
      trips.sort((a, b) => _walked(a).compareTo(_walked(b)));
    }
    return Ok(trips.take(6).toList());
  }

  // ---------------------------------------------------------------- geração

  Trip _build(_Plan plan, int index, LatLng from, LatLng to, TripQuery query,
      int offsetMin, math.Random rnd) {
    final legs = <_Leg>[];
    // Nome do ponto de partida/chegada: o local conhecido mais próximo.
    final fromName = _nearestName(from, 300, all: true) ?? S.current.origin;
    final toName = _nearestName(to, 300, all: true) ?? S.current.destination;
    if (plan == _Plan.walk) {
      legs.add(_Leg.walk(from, to, fromName, toName));
    } else {
      // Paragens de embarque/desembarque: a conhecida mais próxima no sentido
      // da viagem, ou um ponto um pouco ao lado (com um nome genérico).
      var (board, boardName) =
          _stopNear(from, to, 0.08 + rnd.nextDouble() * 0.05, rnd);
      var (alight, alightName) =
          _stopNear(to, from, 0.06 + rnd.nextDouble() * 0.05, rnd);
      final total = _distance(from, to);
      if (_distance(board, alight) < total * 0.4 || boardName == alightName) {
        board = _offset(from, to, 0.1, rnd);
        boardName = _fakeName(board);
        alight = _offset(to, from, 0.1, rnd);
        alightName = _fakeName(alight, 3);
      }
      if (_distance(from, board) > 30) {
        legs.add(_Leg.walk(from, board, fromName, boardName));
      }
      switch (plan) {
        case _Plan.metroBus:
          final mid = _offset(
              LatLng((board.latitude + alight.latitude) / 2,
                  (board.longitude + alight.longitude) / 2),
              to,
              0.0,
              rnd,
              jitter: 0.004);
          final midName = _nearestName(mid, 500) ?? _fakeName(mid, 5);
          legs
            ..add(_Leg.ride('SUBWAY', board, mid, boardName, midName, rnd))
            ..add(_Leg.walk(mid, _nudge(mid, rnd), midName, midName))
            ..add(_Leg.ride(
                'BUS', legs.last.to, alight, midName, alightName, rnd));
        default:
          final mode = switch (plan) {
            _Plan.metro => 'SUBWAY',
            _Plan.rail => 'RAIL',
            _ => 'BUS',
          };
          legs.add(_Leg.ride(mode, board, alight, boardName, alightName, rnd));
      }
      if (_distance(alight, to) > 30) {
        legs.add(_Leg.walk(alight, to, alightName, toName));
      }
    }

    // Horários: encadear os troços a partir da partida (ou para trás, se
    // "chegar até").
    final totalMin = legs.fold<int>(0, (s, l) => s + l.minutes) +
        (legs.length > 3 ? 3 : 0); // espera no transbordo
    final base = DateTime(query.dateTime.year, query.dateTime.month,
        query.dateTime.day, query.dateTime.hour, query.dateTime.minute);
    var t = query.prefs.arriveBy
        ? base.subtract(Duration(minutes: totalMin + offsetMin))
        : base.add(Duration(minutes: offsetMin));
    final start = t;
    final subs = <SubTrip>[];
    for (final (i, leg) in legs.indexed) {
      if (i > 0 && !leg.walk && legs[i - 1].walk && i > 1) {
        t = t.add(const Duration(minutes: 3));
      }
      final dep = t;
      t = t.add(Duration(minutes: leg.minutes));
      subs.add(leg.toSubTrip(dep, t, rnd));
    }

    final changes = legs.where((l) => !l.walk).length - 1;
    return Trip(
      id: 'demo-$index-${start.millisecondsSinceEpoch}',
      subTrips: subs,
      departureTimeToShow: _hm(start),
      arrivalTimeToShow: _hm(t),
      totalTripDuration: _duration(t.difference(start)),
      changes: changes < 0 ? 0 : changes,
      fare: changes < 0 ? null : _demoFare(query),
      realTime: subs.any((s) => s.realTime),
      queryDateTime: query.dateTime,
    );
  }

  /// Tarifa fictícia pela distância em linha reta (Z2 / Z3 / Z4).
  static Map<String, dynamic> _demoFare(TripQuery q) {
    final km = const Distance().as(LengthUnit.Meter, q.origin, q.destination) / 1000;
    final z = km < 4 ? 2 : (km < 9 ? 3 : 4);
    const price = {2: 1.40, 3: 1.85, 4: 2.35};
    const day = {2: 5.35, 3: 7.15, 4: 9.10};
    return {
      'title': 'Z$z',
      'zoneCodes': [for (var i = 1; i <= z; i++) 'DEMO$i'],
      'price': price[z],
      'dayPass': day[z],
      'monthlyPass': {'code': '${z + 1}z', 'price': 30},
    };
  }

  /// Nome do local mais próximo de [p] (só paragens, ou todos com [all]).
  static String? _nearestName(LatLng p, double maxMeters, {bool all = false}) {
    Place? best;
    var bestD = maxMeters;
    for (final s in all ? places : _stops) {
      final d = _distance(p, LatLng(s.lat, s.lon));
      if (d < bestD) {
        bestD = d;
        best = s;
      }
    }
    return best?.name;
  }

  /// Paragem conhecida mais próxima de [p] (até 1,2 km) que fique no sentido
  /// de [towards]; senão, um ponto a [fraction] do caminho, com nome genérico.
  static (LatLng, String) _stopNear(
      LatLng p, LatLng towards, double fraction, math.Random rnd) {
    final total = _distance(p, towards);
    Place? best;
    var bestD = 1200.0;
    for (final s in _stops) {
      final sp = LatLng(s.lat, s.lon);
      final d = _distance(p, sp);
      final rest = _distance(sp, towards);
      if (d < bestD && rest < total + 50 && rest > 300) {
        best = s;
        bestD = d;
      }
    }
    if (best != null) return (LatLng(best.lat, best.lon), best.name);
    final q = _offset(p, towards, fraction, rnd);
    return (q, _fakeName(q));
  }

  /// Nomes genéricos (fictícios) para paragens sem local conhecido perto.
  static const _streetNames = [
    'Rua das Flores',
    'Largo do Rosário',
    'Avenida Central',
    'Rua do Sol',
    'Praça Nova',
    'Rua da Escola',
    'Largo da Igreja',
    'Rua do Mercado',
    'Alameda Verde',
    'Rua da Estação',
    'Rua do Jardim',
    'Travessa do Moinho',
    'Rua do Pinhal',
    'Largo da Fonte',
    'Rua dos Castanheiros',
    'Bairro Novo',
  ];

  /// Nome genérico estável para o ponto [p] ([shift] escolhe outro).
  static String _fakeName(LatLng p, [int shift = 0]) {
    final h =
        ((p.latitude * 1e3).round() * 31 + (p.longitude * 1e3).round()).abs();
    return _streetNames[(h + shift) % _streetNames.length];
  }

  /// Código de paragem a partir do nome (ex.: "Rua das Flores" -> "RUAD1").
  static String _code(String name) {
    final letters = _fold(name).replaceAll(RegExp(r'[^a-z]'), '');
    return '${letters.substring(0, math.min(4, letters.length)).toUpperCase()}1';
  }

  /// Ponto a [fraction] do caminho de [a] para [b], com um desvio lateral.
  static LatLng _offset(LatLng a, LatLng b, double fraction, math.Random rnd,
      {double jitter = 0.0015}) {
    return LatLng(
      a.latitude +
          (b.latitude - a.latitude) * fraction +
          (rnd.nextDouble() - 0.5) * jitter,
      a.longitude +
          (b.longitude - a.longitude) * fraction +
          (rnd.nextDouble() - 0.5) * jitter,
    );
  }

  static LatLng _nudge(LatLng p, math.Random rnd) => LatLng(
      p.latitude + (rnd.nextDouble() - 0.5) * 0.0008,
      p.longitude + (rnd.nextDouble() - 0.5) * 0.0008);

  static int _walked(Trip t) => t.subTrips
      .where((s) => s.isWalk)
      .fold<int>(0, (s, l) => s + (l.distance ?? 0).round());

  // ------------------------------------------------------------ utilitários

  static double _distance(LatLng a, LatLng b) =>
      const Distance().as(LengthUnit.Meter, a, b);

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _hm(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// Mesmo formato da API real: "46min", "1h05min".
  static String _duration(Duration d) {
    final m = d.inMinutes;
    return m < 60 ? '${m}min' : '${m ~/ 60}h${_two(m % 60)}min';
  }

  static String _slug(String s) =>
      _fold(s).replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  /// Minúsculas e sem acentos, para a pesquisa.
  static String _fold(String s) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final buf = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      buf.write(i < 0 ? ch : to[i]);
    }
    return buf.toString();
  }
}

enum _Plan { walk, bus, metro, metroBus, rail }

/// Troço em construção (antes de ter horas).
class _Leg {
  final bool walk;
  final String mode;
  final LatLng from;
  final LatLng to;
  final String? fromName;
  final String? toName;
  final String? line;
  final String? color;
  final String? provider;
  final String? headsign;
  final double meters;
  final int minutes;

  _Leg._(
      this.walk,
      this.mode,
      this.from,
      this.to,
      this.fromName,
      this.toName,
      this.line,
      this.color,
      this.provider,
      this.headsign,
      this.meters,
      this.minutes);

  factory _Leg.walk(LatLng a, LatLng b, String? fromName, String? toName) {
    // Caminho real ~30% mais longo que a linha reta; 1,3 m/s.
    final m = DemoTripRepository._distance(a, b) * 1.3;
    return _Leg._(true, 'WALK', a, b, fromName, toName, null, null, null, null,
        m, math.max(1, (m / 1.3 / 60).round()));
  }

  static const _busColors = [
    'rgb(0,94,184)',
    'rgb(214,40,57)',
    'rgb(0,150,136)',
    'rgb(245,124,0)',
    'rgb(103,58,183)'
  ];
  static const _metroLines = [
    ('A', 'rgb(0,145,210)'),
    ('B', 'rgb(226,30,40)'),
    ('C', 'rgb(132,189,0)'),
    ('D', 'rgb(250,190,0)'),
    ('E', 'rgb(124,92,170)'),
    ('F', 'rgb(240,120,30)'),
  ];
  static const _headsigns = [
    'Centro',
    'Circular',
    'Estação',
    'Litoral',
    'Hospital',
    'Universidade',
    'Aeroporto',
    'Mercado'
  ];

  factory _Leg.ride(String mode, LatLng a, LatLng b, String fromName,
      String toName, math.Random rnd) {
    final straight = DemoTripRepository._distance(a, b);
    final (factor, speedKmh, line, color, provider) = switch (mode) {
      'SUBWAY' => () {
          final l = _metroLines[rnd.nextInt(_metroLines.length)];
          return (
            1.15,
            32.0,
            'M${l.$1}',
            l.$2,
            DemoTripRepository._metroProvider
          );
        }(),
      'RAIL' => (
          1.1,
          50.0,
          'R${1 + rnd.nextInt(3)}',
          'rgb(60,60,60)',
          DemoTripRepository._trainProvider
        ),
      _ => (
          1.35,
          17.0,
          'D${10 + rnd.nextInt(80)}',
          _busColors[rnd.nextInt(_busColors.length)],
          DemoTripRepository._busProvider
        ),
    };
    final m = straight * factor;
    final minutes = math.max(2, (m / (speedKmh / 3.6) / 60).round());
    return _Leg._(false, mode, a, b, fromName, toName, line, color, provider,
        _headsigns[rnd.nextInt(_headsigns.length)], m, minutes);
  }

  SubTrip toSubTrip(DateTime dep, DateTime arr, math.Random rnd) {
    final points = _path(rnd);
    if (walk) {
      return SubTrip(
        isWalk: true,
        mode: 'WALK',
        fromName: fromName,
        toName: toName,
        departureTimeToShow: DemoTripRepository._hm(dep),
        arrivalTimeToShow: DemoTripRepository._hm(arr),
        distance: meters,
        passings: [
          Passing(name: fromName ?? '', point: from),
          Passing(name: toName ?? '', point: to),
        ],
        breakpoints: points,
      );
    }

    // Tempo real (fictício) em ~metade dos troços: atraso de -1 a +4 min.
    final rt = rnd.nextBool();
    final delayMin = rt ? rnd.nextInt(6) - 1 : 0;
    final realDep = dep.add(Duration(minutes: delayMin));
    final realArr = arr.add(Duration(minutes: delayMin));

    // Paragens intermédias ao longo do percurso (~1 a cada 500 m).
    final n = math.max(2, math.min(14, (meters / 500).round() + 1));
    final passings = <Passing>[];
    final used = <String>{fromName!, toName!};
    for (var i = 0; i <= n; i++) {
      final f = i / n;
      final p = points[((points.length - 1) * f).round()];
      final at = realDep.add(Duration(
          seconds: (realArr.difference(realDep).inSeconds * f).round()));
      var name = i == 0
          ? fromName!
          : i == n
              ? toName!
              : DemoTripRepository._nearestName(p, 250) ??
                  DemoTripRepository._fakeName(p);
      if (i > 0 && i < n) {
        // Sem nomes repetidos na mesma linha.
        for (var k = 1; used.contains(name) && k < 16; k++) {
          name = DemoTripRepository._fakeName(p, k);
        }
        used.add(name);
      }
      passings.add(Passing(
        name: name,
        stopCode: DemoTripRepository._code(name),
        isRT: rt,
        point: p,
        departureTimeToShow: DemoTripRepository._hm(at),
        arrivalTimeToShow: DemoTripRepository._hm(at),
      ));
    }

    return SubTrip(
      isWalk: false,
      mode: mode,
      lineCode: line,
      headsign: headsign,
      provider: provider,
      fromName: fromName,
      toName: toName,
      color: color,
      departureTimeToShow: DemoTripRepository._hm(realDep),
      arrivalTimeToShow: DemoTripRepository._hm(realArr),
      scheduledDepartureTimeToShow: rt ? DemoTripRepository._hm(dep) : null,
      departureDelay: delayMin * 60,
      realTime: rt,
      distance: meters,
      passings: passings,
      breakpoints: points,
    );
  }

  /// Percurso no mapa: curva suave entre os dois pontos (não segue ruas).
  List<LatLng> _path(math.Random rnd) {
    const steps = 24;
    final bend = (rnd.nextDouble() - 0.5) * 0.25;
    final dLat = to.latitude - from.latitude;
    final dLon = to.longitude - from.longitude;
    return [
      for (var i = 0; i <= steps; i++)
        () {
          final f = i / steps;
          final side = math.sin(f * math.pi) * bend;
          return LatLng(from.latitude + dLat * f - dLon * side,
              from.longitude + dLon * f + dLat * side);
        }(),
    ];
  }
}
