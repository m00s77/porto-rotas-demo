class Place {
  final String id;
  final String name;

  /// Nome dado pelo utilizador a um favorito (só pontos no mapa).
  final String? customName;
  final String? operator;
  final double lat;
  final double lon;
  final String type;

  /// Logo do operador (URL PNG enviado pela API de pesquisa).
  final String? operatorLogo;

  /// Paragens agrupadas (ex.: "4 paragens"): número e logos dos operadores.
  final int hubCount;
  final List<String> hubOperators;
  final List<String> hubOperatorLogos;

  Place({
    required this.id,
    required this.name,
    this.customName,
    this.operator,
    required this.lat,
    required this.lon,
    required this.type,
    this.operatorLogo,
    this.hubCount = 0,
    this.hubOperators = const [],
    this.hubOperatorLogos = const [],
  });

  /// Nome a mostrar: o dado pelo utilizador, ou o original.
  String get displayName => customName ?? name;

  /// Só os pontos no mapa (moradas, locais) se renomeiam; as paragens não.
  bool get canRename => !isStop && !isHub;

  /// Cópia com outro nome; vazio ou igual ao original repõe o original.
  Place renamed(String newName) {
    final n = newName.trim();
    return Place.fromJson(
        {...toJson(), 'customName': n.isEmpty || n == name ? null : n});
  }

  /// Identifica o local (nome original + posição), para os favoritos.
  String get key =>
      '${name.toLowerCase()}|${lat.toStringAsFixed(5)}|${lon.toStringAsFixed(5)}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'customName': customName,
        'operator': operator,
        'lat': lat,
        'lon': lon,
        'type': type,
        'operatorLogo': operatorLogo,
        'hubCount': hubCount,
        'hubOperators': hubOperators,
        'hubOperatorLogos': hubOperatorLogos,
      };

  bool get isStop => type == 'stop';
  bool get isHub => hubCount > 1;

  /// Logos a mostrar (sem repetidos): os do grupo, ou o do operador.
  List<String> get logos {
    final all = <String>{
      ...hubOperatorLogos,
      if (operatorLogo != null) operatorLogo!
    };
    return all.where((u) => u.startsWith('http')).toList();
  }

  factory Place.fromJson(Map<String, dynamic> json) {
    // Helper seguro para extrair double
    double? parseCoord(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    List<String> parseStrings(dynamic v) => v is List
        ? v.where((e) => e != null).map((e) => e.toString()).toList()
        : const [];

    final lat = parseCoord(json['lat'] ?? json['latitude'] ?? json['y']);
    final lon = parseCoord(json['lon'] ?? json['longitude'] ?? json['x']);

    return Place(
      id: (json['id'] ?? json['stopId'] ?? '$lat,$lon').toString(),
      name: (json['name'] ?? 'Desconhecido').toString(),
      customName: json['customName']?.toString(),
      operator: json['operator']?.toString(),
      lat: lat ?? 0.0,
      lon: lon ?? 0.0,
      type: (json['type'] ?? 'stop').toString(),
      operatorLogo: json['operatorLogo']?.toString(),
      hubCount: (json['hubCount'] as num?)?.toInt() ?? 0,
      hubOperators: parseStrings(json['hubOperators']),
      hubOperatorLogos: parseStrings(json['hubOperatorLogos']),
    );
  }
}
