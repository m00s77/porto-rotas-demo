import 'package:flutter/foundation.dart';
import '../core/result.dart';
import '../data/trip_repository.dart';
import '../domain/departure.dart';
import '../models/trip.dart';
import '../services/clock_service.dart';
import '../services/reminder_notifier.dart';

enum ReminderToggle { started, stopped, denied, unavailable }

/// Lembrete de partida (o sininho do resumo): um de cada vez.
///
/// Enquanto está ativo, a notificação fixa mantém a app em 2.º plano e, a cada
/// [refreshEvery], volta a pedir a rota para seguir atrasos em tempo real e
/// reagendar o alarme. Desliga-se sozinho depois da partida.
class ReminderController extends ChangeNotifier {
  ReminderController({
    required TripRepository repository,
    required ReminderNotifier notifier,
    required ClockService clock,
    this.refreshEvery = const Duration(minutes: 2),
  })  : _repo = repository,
        _notifier = notifier,
        _clock = clock {
    _clock.addListener(_onTick);
    _notifier.onStopRequested = stop;
  }

  final TripRepository _repo;
  final ReminderNotifier _notifier;
  final ClockService _clock;
  final Duration refreshEvery;

  Reminder? active;
  TripQuery? _query;
  bool _alarmDone = false;
  DateTime? _lastRefresh;
  bool _refreshing = false;

  /// O sininho desta rota está ligado?
  bool isActiveFor(Trip? trip) {
    final leg = trip == null ? null : firstVehicleLeg(trip);
    return active != null && leg != null && vehicleKey(leg) == active!.key;
  }

  /// Liga o lembrete para o 1.º veículo de [trip] ou desliga-o se já estiver ligado.
  Future<ReminderToggle> toggle(Trip trip, TripQuery query) async {
    if (isActiveFor(trip)) {
      await stop();
      return ReminderToggle.stopped;
    }
    final leg = firstVehicleLeg(trip);
    final dep = leg == null ? null : legDeparture(leg, query.dateTime);
    if (leg == null || dep == null || !dep.isAfter(_clock.now)) {
      return ReminderToggle.unavailable;
    }
    if (!await _notifier.requestPermission()) return ReminderToggle.denied;

    active = Reminder(
      key: vehicleKey(leg),
      departure: dep,
      mode: leg.mode,
      line: leg.lineCode ?? '',
      headsign: leg.headsign,
      stop: leg.fromName,
    );
    _query = query;
    _alarmDone = !active!.alarmAt.isAfter(_clock.now); // < 5 min: toca já
    _lastRefresh = _clock.now;
    notifyListeners();
    await _notifier.show(active!);
    return ReminderToggle.started;
  }

  Future<void> stop() async {
    if (active == null) return;
    active = null;
    _query = null;
    notifyListeners();
    await _notifier.cancel();
  }

  void _onTick() {
    final r = active;
    if (r == null) return;
    final now = _clock.now;
    if (now.isAfter(r.departure.add(const Duration(minutes: 1)))) {
      stop(); // já partiu
      return;
    }
    if (!now.isBefore(r.alarmAt)) _alarmDone = true;
    if (!_alarmDone &&
        (_lastRefresh == null ||
            now.difference(_lastRefresh!) >= refreshEvery)) {
      refreshNow();
    }
  }

  /// Volta a pedir a rota e segue o mesmo veículo (atrasos em tempo real).
  @visibleForTesting
  Future<void> refreshNow() async {
    final q = _query, r = active;
    if (q == null || r == null || _refreshing) return;
    _refreshing = true;
    _lastRefresh = _clock.now;
    try {
      final now = _clock.now;
      final at = q.dateTime.isAfter(now) ? q.dateTime : now;
      final res = await _repo.planTrip(TripQuery(
          origin: q.origin,
          destination: q.destination,
          dateTime: at,
          prefs: q.prefs));
      if (res is! Ok<List<Trip>> || active?.key != r.key) return;
      for (final trip in res.value) {
        final leg = firstVehicleLeg(trip);
        if (leg == null || vehicleKey(leg) != r.key) continue;
        final dep = legDeparture(leg, at);
        if (dep == null || dep == r.departure) return;
        active = r.withDeparture(dep);
        final rearm = !_alarmDone;
        if (!active!.alarmAt.isAfter(_clock.now)) _alarmDone = true;
        notifyListeners();
        await _notifier.show(active!, rearmAlarm: rearm);
        return;
      }
    } finally {
      _refreshing = false;
    }
  }

  @override
  void dispose() {
    _clock.removeListener(_onTick);
    _notifier.onStopRequested = null;
    super.dispose();
  }
}
