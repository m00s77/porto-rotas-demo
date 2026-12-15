import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/strings.dart';

/// Lembrete para apanhar um veículo: [lead] antes da partida, o telemóvel toca.
@immutable
class Reminder {
  /// Identifica o veículo (modo, linha, paragem, hora prevista) entre pesquisas.
  final String key;
  final DateTime departure;
  final String mode;
  final String line;
  final String? headsign;
  final String? stop;

  static const lead = Duration(minutes: 5);

  const Reminder({
    required this.key,
    required this.departure,
    required this.mode,
    required this.line,
    this.headsign,
    this.stop,
  });

  DateTime get alarmAt => departure.subtract(lead);

  Reminder withDeparture(DateTime d) => Reminder(
      key: key,
      departure: d,
      mode: mode,
      line: line,
      headsign: headsign,
      stop: stop);

  String get modeName => switch (mode) {
        'SUBWAY' || 'TRAM' => S.current.modeSubway,
        'RAIL' => S.current.modeRail,
        'FERRY' => S.current.modeFerry,
        _ => S.current.modeBus,
      };

  String get _hhmm =>
      '${departure.hour.toString().padLeft(2, '0')}:${departure.minute.toString().padLeft(2, '0')}';

  /// "Autocarro 904 → VILA D ESTE"
  String get title =>
      '$modeName $line${(headsign ?? '').isNotEmpty ? ' → $headsign' : ''}';

  /// "Parte às 23:17 de TRINDADE"
  String get departureText => S.current.departsAt(_hhmm, stop);
}

/// Mostra o lembrete ao sistema. Interface para os testes não dependerem do Android.
abstract class ReminderNotifier {
  /// Pede autorização para notificações; false se o utilizador recusar.
  Future<bool> requestPermission();

  /// Notificação fixa (também no ecrã de bloqueio) com contagem decrescente, que
  /// mantém a app ativa em 2.º plano, e alarme agendado para [Reminder.alarmAt].
  /// Com [rearmAlarm] false só atualiza a notificação fixa (o alarme já tocou).
  Future<void> show(Reminder r, {bool rearmAlarm = true});

  Future<void> cancel();

  /// Toques em "Desligar" na notificação.
  set onStopRequested(VoidCallback? cb);
}

/// Implementação com flutter_local_notifications (Android).
class LocalReminderNotifier implements ReminderNotifier {
  LocalReminderNotifier({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  VoidCallback? _onStop;
  bool _ready = false;

  static const _ongoingId = 7101;
  static const _alarmId = 7102;
  static const _stopAction = 'stop';
  static const _brand = Color(0xFF163A8A);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  set onStopRequested(VoidCallback? cb) => _onStop = cb;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) {
        if (r.actionId == _stopAction) _onStop?.call();
      },
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _android;
    if (android == null) return false;
    final notifications =
        await android.requestNotificationsPermission() ?? true;
    if (!notifications) return false;
    // Alarme à hora exata: se ainda não autorizado, abre "Alarmes e lembretes".
    // Recusado, o alarme toca na mesma, mas o Android pode atrasá-lo uns minutos.
    if (!(await android.canScheduleExactNotifications() ?? true)) {
      await android.requestExactAlarmsPermission();
    }
    return true;
  }

  @override
  Future<void> show(Reminder r, {bool rearmAlarm = true}) async {
    await _init();
    final android = _android;
    if (android == null) return;

    // 1) Notificação fixa: contagem decrescente nativa até à partida.
    final ongoing = AndroidNotificationDetails(
      'reminder_ongoing',
      S.current.ongoingChannel,
      channelDescription: S.current.ongoingChannelDesc,
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      showWhen: true,
      when: r.departure.millisecondsSinceEpoch,
      usesChronometer: true,
      chronometerCountDown: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.reminder,
      color: _brand,
      actions: [
        AndroidNotificationAction(_stopAction, S.current.stopReminder,
            showsUserInterface: true, cancelNotification: true),
      ],
    );
    final body = '${r.departureText} · ${S.current.alarmBefore}';
    // O serviço em 1.º plano mantém a app viva (e a atualizar o tempo real).
    await android.startForegroundService(
      id: _ongoingId,
      title: r.title,
      body: body,
      notificationDetails: ongoing,
      startType: AndroidServiceStartType.startNotSticky,
      foregroundServiceTypes: {
        AndroidServiceForegroundType.foregroundServiceTypeSpecialUse
      },
    );

    if (!rearmAlarm) return;

    // 2) Alarme: som e vibração quando faltarem 5 min (já, se faltar menos).
    final alarm = AndroidNotificationDetails(
      'reminder_alarm',
      S.current.alarmChannel,
      channelDescription: S.current.alarmChannelDesc,
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 600, 300, 600, 300, 900]),
      // Repete o som até ser visto, no máximo 1 minuto.
      additionalFlags: Int32List.fromList([4]), // FLAG_INSISTENT
      timeoutAfter: 60000,
      color: _brand,
    );
    final alarmTitle = S.current.alarmTitle;
    await _plugin.cancel(id: _alarmId);
    if (r.alarmAt.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      final exact = await android.canScheduleExactNotifications() ?? false;
      await _plugin.zonedSchedule(
        id: _alarmId,
        title: alarmTitle,
        body: '${r.title} · ${r.departureText}',
        scheduledDate: tz.TZDateTime.from(r.alarmAt.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(android: alarm),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } else {
      await _plugin.show(
        id: _alarmId,
        title: S.current.alarmTitleLess,
        body: '${r.title} · ${r.departureText}',
        notificationDetails: NotificationDetails(android: alarm),
      );
    }
  }

  @override
  Future<void> cancel() async {
    if (!_ready) return;
    await _plugin.cancel(id: _alarmId);
    await _android?.stopForegroundService();
    await _plugin.cancel(id: _ongoingId);
  }
}
