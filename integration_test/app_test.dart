import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:porto_rotas_demo/config/app_config.dart';
import 'package:porto_rotas_demo/main.dart' as app;
import 'package:porto_rotas_demo/services/ios_reminder_notifier.dart';
import 'package:porto_rotas_demo/services/reminder_notifier.dart';
import 'package:porto_rotas_demo/widgets/search_field.dart';
import 'package:porto_rotas_demo/widgets/trip_card.dart';
import 'package:porto_rotas_demo/widgets/trip_detail_timeline.dart';

/// Percurso principal, ponta a ponta, num telemóvel ou simulador.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // pumpAndSettle não serve: há animações e tiles do mapa sempre a carregar.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Não apareceu: $finder');
  }

  /// Fica uns segundos no ecrã, a desenhar: tiles do mapa e capturas do CI.
  Future<void> look(WidgetTester tester) async {
    final end = DateTime.now().add(const Duration(seconds: 12));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> choose(
      WidgetTester tester, int field, String query, String name) async {
    final box = find.byType(SearchField).at(field);
    await tester.enterText(
        find.descendant(of: box, matching: find.byType(TextField)), query);
    final option =
        find.descendant(of: box, matching: find.widgetWithText(ListTile, name));
    await waitFor(tester, option);
    await tester.tap(option.first);
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('pesquisar, ver rotas, abrir o detalhe, voltar e ver a versão',
      (tester) async {
    await app.main();
    await waitFor(tester, find.byType(SearchField));
    await choose(tester, 0, 'trindade', 'Trindade');
    await choose(tester, 1, 'matosinhos sul', 'Matosinhos Sul');
    await waitFor(tester, find.byType(TripCard));
    await look(tester);

    await tester.tap(find.byType(TripCard).first);
    await waitFor(tester, find.byType(TripDetailTimeline));
    await look(tester);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await waitFor(tester, find.byType(TripCard));

    await tester.tap(find.byIcon(Icons.tune));
    await waitFor(tester, find.textContaining(AppConfig.appVersion));
    await look(tester);
  });

  testWidgets('iOS: o lembrete fica agendado no sistema', (tester) async {
    final ios = FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()!;
    // Autorização provisória: não abre o pedido do sistema.
    await ios.requestPermissions(alert: true, sound: true, provisional: true);

    final notifier = IosReminderNotifier();
    await notifier.show(Reminder(
        key: 'k',
        departure: DateTime.now().add(const Duration(minutes: 30)),
        mode: 'BUS',
        line: 'D42'));
    final pending = await ios.pendingNotificationRequests();
    expect(pending.map((p) => p.id), contains(IosReminderNotifier.alarmId));

    await notifier.cancel();
    expect(await ios.pendingNotificationRequests(), isEmpty);
  }, skip: defaultTargetPlatform != TargetPlatform.iOS);
}
