import 'dart:async';
import 'package:flutter/foundation.dart';

/// Relógio partilhado: avisa só quando muda o minuto. Apenas os widgets que
/// mostram horas ou contagens o ouvem, o resto do ecrã não se redesenha.
class ClockService extends ChangeNotifier {
  final DateTime Function() _now;
  Timer? _timer;
  int _minute;

  ClockService(
      {DateTime Function()? now, Duration tick = const Duration(seconds: 5)})
      : _now = now ?? DateTime.now,
        _minute = _key((now ?? DateTime.now)()) {
    _timer = Timer.periodic(tick, (_) => check());
  }

  DateTime get now => _now();

  static int _key(DateTime d) => d.day * 1440 + d.hour * 60 + d.minute;

  @visibleForTesting
  void check() {
    final k = _key(_now());
    if (k == _minute) return;
    _minute = k;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
