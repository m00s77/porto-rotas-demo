import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/strings.dart';
import 'reminder_notifier.dart';

/// Lembrete no iPhone.
///
/// O iOS não tem serviço em 1.º plano nem contagem decrescente numa notificação
/// normal. Por isso: um aviso silencioso com a hora de partida e o botão
/// "Desligar", e o alarme agendado no sistema, que toca com a app fechada. Os
/// atrasos em tempo real só são seguidos enquanto a app está ativa.
class IosReminderNotifier implements ReminderNotifier {
  IosReminderNotifier({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  VoidCallback? _onStop;

  /// Idioma do botão já registado no sistema (null: ainda por iniciar).
  String? _language;

  static const ongoingId = 7101;
  static const alarmId = 7102;
  static const stopAction = 'stop';
  static const _category = 'reminder';

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  @override
  set onStopRequested(VoidCallback? cb) => _onStop = cb;

  Future<void> _init() async {
    final s = S.current;
    if (_language == s.code) return;
    if (_language == null) tzdata.initializeTimeZones();
    await _ios?.initialize(
      settings: DarwinInitializationSettings(
        // A autorização só se pede quando se liga o primeiro lembrete.
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
        notificationCategories: [
          DarwinNotificationCategory(_category, actions: [
            DarwinNotificationAction.plain(stopAction, s.stopReminder,
                options: {DarwinNotificationActionOption.foreground}),
          ]),
        ],
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );
    _language = s.code;
  }

  Future<void> _onResponse(NotificationResponse r) async {
    if (r.actionId != stopAction) return;
    await cancel(); // mesmo que a app já não se lembre do lembrete
    _onStop?.call();
  }

  /// No arranque: se a app foi aberta por "Desligar lembrete", apaga o alarme.
  Future<void> handleLaunch() async {
    try {
      await _init();
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        await _onResponse(response);
      }
    } catch (e) {
      debugPrint('reminder launch: $e'); // nunca impedir o arranque
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> show(Reminder r, {bool rearmAlarm = true}) async {
    await _init();
    final ios = _ios;
    if (ios == null) return;
    final body = '${r.title} · ${r.departureText}';

    // 1) Aviso silencioso, atualizado se a hora de partida mudar.
    await ios.show(
      id: ongoingId,
      title: r.title,
      body: '${r.departureText} · ${S.current.alarmBefore}',
      notificationDetails: const DarwinNotificationDetails(
        categoryIdentifier: _category,
        interruptionLevel: InterruptionLevel.passive,
        presentBanner: false,
        presentList: true,
        presentSound: false,
      ),
    );
    if (!rearmAlarm) return;

    // 2) Alarme: 5 min antes, ou já se faltar menos.
    const alarm = DarwinNotificationDetails(
      categoryIdentifier: _category,
      interruptionLevel: InterruptionLevel.active,
      presentBanner: true,
      presentList: true,
      presentSound: true,
    );
    await ios.cancel(id: alarmId);
    if (r.alarmAt.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      await ios.zonedSchedule(
        id: alarmId,
        title: S.current.alarmTitle,
        body: body,
        scheduledDate: tz.TZDateTime.from(r.alarmAt.toUtc(), tz.UTC),
        notificationDetails: alarm,
      );
    } else {
      await ios.show(
        id: alarmId,
        title: S.current.alarmTitleLess,
        body: body,
        notificationDetails: alarm,
      );
    }
  }

  @override
  Future<void> cancel() async {
    await _ios?.cancel(id: alarmId);
    await _ios?.cancel(id: ongoingId);
  }
}
