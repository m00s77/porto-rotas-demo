import 'package:porto_rotas_demo/core/result.dart';
import 'package:porto_rotas_demo/data/trip_repository.dart';
import 'package:porto_rotas_demo/models/preferences.dart';
import 'package:porto_rotas_demo/models/trip.dart';
import 'package:porto_rotas_demo/services/clock_service.dart';
import 'package:porto_rotas_demo/services/reminder_notifier.dart';
import 'package:porto_rotas_demo/viewmodels/reminder_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import '../support.dart';

class FakeNotifier implements ReminderNotifier {
  bool allow = true;
  final shown = <(Reminder, bool)>[];
  int cancels = 0;
  VoidCallback? stopCb;

  @override
  Future<bool> requestPermission() async => allow;
  @override
  Future<void> show(Reminder r, {bool rearmAlarm = true}) async =>
      shown.add((r, rearmAlarm));
  @override
  Future<void> cancel() async => cancels++;
  @override
  set onStopRequested(VoidCallback? cb) => stopCb = cb;
}

/// Viagens do fixture com o D42 (previsto 17:55) a partir às [dep].
List<Trip> tripsWithD42At(String dep) {
  final json = planFixture();
  final trips = (json['trips'] as List).cast<Map<String, dynamic>>();
  (trips[2]['subTrips'] as List)[1]['departureTimeToShow'] = dep;
  return trips.map((e) => Trip.fromJson(e, fixtureDate)).toList();
}

void main() {
  late DateTime now;
  late ClockService clock;
  late FakeNotifier notifier;
  late FakeTripRepository repo;
  late ReminderController ctrl;
  final query = TripQuery(
    origin: const LatLng(41.112, -8.605),
    destination: const LatLng(41.0955, -8.577),
    dateTime: fixtureDate,
    prefs: const AppPreferences(),
  );

  setUp(() {
    now = fixtureDate; // 18:07; o D42 parte às 18:21 (tempo real)
    clock = ClockService(now: () => now, tick: const Duration(hours: 1));
    notifier = FakeNotifier();
    repo = FakeTripRepository();
    ctrl =
        ReminderController(repository: repo, notifier: notifier, clock: clock);
  });
  tearDown(() {
    ctrl.dispose();
    clock.dispose();
  });

  test('sininho liga e desliga o lembrete do 1.º veículo', () async {
    final trip = fixtureTrips()[2];
    expect(await ctrl.toggle(trip, query), ReminderToggle.started);
    expect(ctrl.isActiveFor(trip), isTrue);
    expect(ctrl.isActiveFor(fixtureTrips()[1]), isFalse);
    final r = notifier.shown.single.$1;
    expect(r.departure, DateTime(2026, 12, 14, 18, 21));
    expect(r.alarmAt, DateTime(2026, 12, 14, 18, 16));
    expect(r.line, 'D42');
    expect(r.title, startsWith('Autocarro D42'));

    expect(await ctrl.toggle(trip, query), ReminderToggle.stopped);
    expect(ctrl.active, isNull);
    expect(notifier.cancels, 1);
  });

  test('sem permissão de notificações não liga', () async {
    notifier.allow = false;
    expect(await ctrl.toggle(fixtureTrips()[2], query), ReminderToggle.denied);
    expect(ctrl.active, isNull);
    expect(notifier.shown, isEmpty);
  });

  test('atraso em tempo real reagenda o alarme', () async {
    await ctrl.toggle(fixtureTrips()[2], query);
    repo.planResult = Ok(tripsWithD42At('18:24'));
    now = fixtureDate.add(const Duration(minutes: 2));
    await ctrl.refreshNow();
    expect(ctrl.active!.departure, DateTime(2026, 12, 14, 18, 24));
    expect(notifier.shown.last.$2, isTrue, reason: 'alarme ainda por tocar');
    expect(repo.planCalls.single.dateTime, now);
  });

  test('desliga-se sozinho depois da partida e pelo botão da notificação',
      () async {
    await ctrl.toggle(fixtureTrips()[2], query);
    now = DateTime(2026, 12, 14, 18, 23);
    clock.check();
    await Future<void>.delayed(Duration.zero);
    expect(ctrl.active, isNull);

    now = fixtureDate;
    expect(await ctrl.toggle(fixtureTrips()[2], query), ReminderToggle.started);
    notifier.stopCb!();
    await Future<void>.delayed(Duration.zero);
    expect(ctrl.active, isNull);
  });
}
