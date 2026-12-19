import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

class Trip {
  final String id;
  final List<SubTrip> subTrips;
  final String? departureTimeToShow;
  final String? arrivalTimeToShow;
  final String? totalTripDuration;
  final int changes;
  final Map<String, dynamic>? fare;
  final bool realTime;
  final DateTime queryDateTime;

  Trip({
    required this.id,
    required this.subTrips,
    this.departureTimeToShow,
    this.arrivalTimeToShow,
    this.totalTripDuration,
    this.changes = 0,
    this.fare,
    this.realTime = false,
    required this.queryDateTime,
  });

  factory Trip.fromJson(Map<String, dynamic> json, DateTime queryDt) {
    final subs = (json['subTrips'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((e) => SubTrip.fromJson(e))
        .toList();

    return Trip(
      id: (json['id'] ?? json['tripId'] ?? UniqueKey().toString()).toString(),
      subTrips: subs,
      departureTimeToShow: json['departureTimeToShow']?.toString(),
      arrivalTimeToShow: json['arrivalTimeToShow']?.toString(),
      totalTripDuration: json['totalTripDuration']?.toString(),
      changes: (json['changes'] ?? json['transfers'] ?? 0) as int,
      fare: json['fare'] as Map<String, dynamic>?,
      realTime: _parseBool(json['realTime']) || _parseBool(json['isRealTime']),
      queryDateTime: queryDt,
    );
  }

  /// Título de transporte da rota (null se não vier).
  Fare? get fareInfo => Fare.tryParse(fare);

  static bool _parseBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    final s = v.toString().toLowerCase();
    return s == 'true' || s == '1' || s == 'realtime' || s == 'real_time';
  }

  bool get isPast {
    final now = DateTime.now();
    final selDay =
        DateTime(queryDateTime.year, queryDateTime.month, queryDateTime.day);
    final today = DateTime(now.year, now.month, now.day);
    if (selDay.isAfter(today)) return false;
    if (selDay.isBefore(today)) return true;

    final firstSub = subTrips.firstOrNull;
    final depStr = departureTimeToShow ?? firstSub?.departureTimeToShow ?? '';
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(depStr);
    if (match == null) return false;
    final depMin = int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
    final nowMin = now.hour * 60 + now.minute;
    if (queryDateTime.hour >= 18 && depMin < 360) return false;
    return depMin < nowMin;
  }

  bool get hasRealTime {
    if (realTime) return true;
    for (final s in subTrips) {
      if (s.isWalk) continue;
      if (s.realTime ||
          s.scheduledDepartureTimeToShow != null ||
          (s.departureDelay ?? 0) != 0) {
        return true;
      }
      if (s.passings.any((p) => p.isRT)) return true;
    }
    return false;
  }
}

class SubTrip {
  final bool isWalk;
  final String mode;
  final String? lineCode;
  final String? headsign;

  /// Operador (ex.: "Demo Bus", "Demo Metro").
  final String? provider;
  final String? fromName;
  final String? toName;
  final String? color;
  final String? formattedLineBackColor;
  final String? departureTimeToShow;
  final String? arrivalTimeToShow;
  final num? distance;
  final List<Passing> passings;
  final bool realTime;
  final String? scheduledDepartureTimeToShow;
  final int? departureDelay;
  final List<LatLng> breakpoints;

  SubTrip({
    required this.isWalk,
    required this.mode,
    this.lineCode,
    this.headsign,
    this.provider,
    this.fromName,
    this.toName,
    this.color,
    this.formattedLineBackColor,
    this.departureTimeToShow,
    this.arrivalTimeToShow,
    this.distance,
    required this.passings,
    this.realTime = false,
    this.scheduledDepartureTimeToShow,
    this.departureDelay,
    required this.breakpoints,
  });

  factory SubTrip.fromJson(Map<String, dynamic> json) {
    final modeStr = (json['mode'] ?? '').toString().toUpperCase();
    final walk = json['isWalking'] == true || modeStr == 'WALK';

    final List<LatLng> parsedBreakpoints = (json['breakpoints'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((bp) {
          final lat = (bp['lat'] ?? bp['latitude'] ?? bp['y']) as num?;
          final lon = (bp['lon'] ?? bp['longitude'] ?? bp['x']) as num?;
          if (lat != null && lon != null) {
            return LatLng(lat.toDouble(), lon.toDouble());
          }
          return null;
        })
        .whereType<LatLng>()
        .toList();

    final passings = (json['passings'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Passing.fromJson)
        .toList();

    return SubTrip(
      isWalk: walk,
      mode: modeStr,
      lineCode: json['lineCode']?.toString(),
      // Destino da linha: a API envia-o na 1.ª paragem ("destination").
      headsign: _nonEmpty(json['headsign']) ??
          _nonEmpty((json['passings'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .firstOrNull?['destination']),
      provider: _nonEmpty(json['provider']),
      // A API só traz os nomes nas paragens; vazios na origem e no destino.
      fromName: _nonEmpty(json['fromName']) ?? _stopLabel(passings.firstOrNull),
      toName: _nonEmpty(json['toName']) ?? _stopLabel(passings.lastOrNull),
      color: json['color']?.toString(),
      formattedLineBackColor: json['formattedLineBackColor']?.toString(),
      departureTimeToShow: json['departureTimeToShow']?.toString(),
      arrivalTimeToShow: json['arrivalTimeToShow']?.toString(),
      distance: json['distance'] as num?,
      passings: passings,
      realTime: Trip._parseBool(json['realTime']) ||
          Trip._parseBool(json['isRealTime']),
      scheduledDepartureTimeToShow:
          json['scheduledDepartureTimeToShow']?.toString(),
      departureDelay: (json['departureDelay'] as num?)?.toInt(),
      breakpoints: parsedBreakpoints,
    );
  }

  static String? _nonEmpty(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  static String? _stopLabel(Passing? p) =>
      p == null || p.name.trim().isEmpty ? null : p.label;

  /// Atraso/adiantamento em minutos (tempo real); 0 se não houver.
  int get delayMinutes => ((departureDelay ?? 0) / 60).round();

  /// Hora prevista (horário) quando difere da hora em tempo real.
  String? get scheduledIfChanged => (scheduledDepartureTimeToShow != null &&
          scheduledDepartureTimeToShow != departureTimeToShow)
      ? scheduledDepartureTimeToShow
      : null;

  Color get lineColor {
    final code = (lineCode ?? '').toUpperCase();
    final raw = (color ?? formattedLineBackColor ?? '').trim();
    // A API envia "rgb(r,g,b)"; branco é o valor por omissão dela (sem cor definida).
    final rgb = RegExp(r'^rgba?\((\d+),\s*(\d+),\s*(\d+)').firstMatch(raw);
    if (rgb != null) {
      final c = Color.fromARGB(255, int.parse(rgb.group(1)!),
          int.parse(rgb.group(2)!), int.parse(rgb.group(3)!));
      if (c != const Color(0xFFFFFFFF)) return c;
    }
    if (raw.startsWith('#') && (raw.length == 7 || raw.length == 9)) {
      final hex = raw.length == 7 ? 'FF${raw.substring(1)}' : raw.substring(1);
      return Color(int.tryParse(hex, radix: 16) ?? 0xFFA4BF62);
    }
    if (code == 'D') return const Color(0xFFEAB308);
    return const Color(0xFFA4BF62);
  }
}

class Passing {
  final String name;
  final bool isRT;
  final String? departureTimeToShow;
  final String? arrivalTimeToShow;

  /// Posição da paragem. Atenção: na API `x` é a latitude e `y` a longitude.
  final LatLng? point;

  /// Código da paragem (ex.: "SO1").
  final String? stopCode;

  Passing(
      {required this.name,
      this.isRT = false,
      this.departureTimeToShow,
      this.arrivalTimeToShow,
      this.point,
      this.stopCode});

  /// "STO. OVÍDIO (SO1)" quando há código.
  String get label =>
      (stopCode == null || stopCode!.isEmpty) ? name : '$name ($stopCode)';

  static LatLng? _parsePoint(Map<String, dynamic> json) {
    final lat = json['x'] ?? json['lat'] ?? json['latitude'];
    final lon = json['y'] ?? json['lon'] ?? json['longitude'];
    if (lat is! num || lon is! num) return null;
    if (lat == 0 && lon == 0) return null;
    return LatLng(lat.toDouble(), lon.toDouble());
  }

  factory Passing.fromJson(Map<String, dynamic> json) => Passing(
        point: _parsePoint(json),
        stopCode: json['stopCode']?.toString(),
        name: (json['name'] ?? '').toString(),
        isRT:
            Trip._parseBool(json['isRT']) || Trip._parseBool(json['realTime']),
        departureTimeToShow: json['departureTimeToShow']?.toString(),
        arrivalTimeToShow: json['arrivalTimeToShow']?.toString(),
      );
}


/// Título de transporte necessário (ex.: Z2), vindo do campo `fare`.
class Fare {
  final String title;
  final List<String> zoneCodes;
  final double? price;
  final double? dayPass;
  final int? monthlyZones;
  final double? monthlyPrice;

  const Fare(
      {required this.title,
      this.zoneCodes = const [],
      this.price,
      this.dayPass,
      this.monthlyZones,
      this.monthlyPrice});

  static double? _num(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

  static Fare? tryParse(Map<String, dynamic>? m) {
    if (m == null) return null;
    final title = (m['title'] ?? '').toString().trim();
    if (title.isEmpty) return null;
    final mp = m['monthlyPass'];
    int? mz;
    double? mprice;
    if (mp is Map) {
      mz = int.tryParse(RegExp(r'\d+')
              .firstMatch('${mp['code'] ?? mp['label'] ?? ''}')
              ?.group(0) ??
          '');
      mprice = _num(mp['price']);
    }
    return Fare(
      title: title,
      zoneCodes: (m['zoneCodes'] as List? ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      price: _num(m['price']),
      dayPass: _num(m['dayPass']),
      monthlyZones: mz,
      monthlyPrice: mprice,
    );
  }
}
