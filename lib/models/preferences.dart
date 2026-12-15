class AppPreferences {
  final bool arriveBy;
  final String optimize;
  final int maxWalk;
  final Set<String> modes;

  const AppPreferences({
    this.arriveBy = false,
    this.optimize = 'fastest',
    this.maxWalk = 1500,
    this.modes = const {'WALK', 'TRANSIT'},
  });

  factory AppPreferences.defaultPrefs() => const AppPreferences();

  AppPreferences copyWith({
    bool? arriveBy,
    String? optimize,
    int? maxWalk,
    Set<String>? modes,
  }) {
    return AppPreferences(
      arriveBy: arriveBy ?? this.arriveBy,
      optimize: optimize ?? this.optimize,
      maxWalk: maxWalk ?? this.maxWalk,
      modes: modes ?? this.modes,
    );
  }

  Map<String, dynamic> toJson() => {
        'arriveBy': arriveBy,
        'optimize': optimize,
        'maxWalk': maxWalk,
        'modes': modes.toList(),
      };

  factory AppPreferences.fromJson(Map<String, dynamic> json) => AppPreferences(
        arriveBy: json['arriveBy'] ?? false,
        optimize: json['optimize'] ?? 'fastest',
        maxWalk: json['maxWalk'] ?? 1500,
        modes: (json['modes'] as List?)?.map((e) => e.toString()).toSet() ??
            {'WALK', 'TRANSIT'},
      );
}
