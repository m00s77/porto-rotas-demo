import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porto_rotas_demo/services/ios_reminder_notifier.dart';
import 'package:porto_rotas_demo/services/reminder_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  Map<String, Object?>? launch;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
    calls = [];
    launch = null;
    messenger.setMockMethodCallHandler(channel, (c) async {
      calls.add(c);
      return switch (c.method) {
        'initialize' || 'requestPermissions' => true,
        'getNotificationAppLaunchDetails' => launch,
        _ => null,
      };
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  Reminder leavingIn(Duration d) => Reminder(
      key: 'k',
      departure: DateTime.now().add(d),
      mode: 'BUS',
      line: 'D42',
      headsign: 'Gaia',
      stop: 'Trindade');
  List<MethodCall> named(String m) =>
      calls.where((c) => c.method == m).toList();

  test('agenda o alarme 5 min antes e mostra um aviso silencioso', () async {
    final r = leavingIn(const Duration(minutes: 30));
    final n = IosReminderNotifier();
    expect(await n.requestPermission(), isTrue);
    await n.show(r);

    expect((named('show').single.arguments as Map)['id'],
        IosReminderNotifier.ongoingId);
    final alarm = named('zonedSchedule').single.arguments as Map;
    expect(alarm['id'], IosReminderNotifier.alarmId);
    final at = r.alarmAt.toUtc().toIso8601String().substring(0, 19);
    expect(alarm['scheduledDateTime'], startsWith(at));
    // A autorização não é pedida ao iniciar, só ao ligar o lembrete.
    expect((named('initialize').single.arguments as Map).toString(),
        contains('requestAlertPermission: false'));
  });

  test('a menos de 5 min avisa já; sem rearmar não mexe no alarme', () async {
    final n = IosReminderNotifier();
    await n.show(leavingIn(const Duration(minutes: 3)));
    expect(named('zonedSchedule'), isEmpty);
    expect(named('show'), hasLength(2));

    calls.clear();
    await n.show(leavingIn(const Duration(minutes: 3)), rearmAlarm: false);
    expect(named('show'), hasLength(1));
    expect(named('cancel'), isEmpty);
  });

  test('"Desligar" com a app fechada apaga o alarme no arranque', () async {
    launch = {
      'notificationLaunchedApp': true,
      'notificationResponse': {
        'notificationId': IosReminderNotifier.ongoingId,
        'actionId': IosReminderNotifier.stopAction,
        'notificationResponseType':
            NotificationResponseType.selectedNotificationAction.index,
      },
    };
    await IosReminderNotifier().handleLaunch();
    expect(named('cancel'), hasLength(2));
  });
}
