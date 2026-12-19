import 'package:porto_rotas_demo/l10n/strings.dart';
import 'package:porto_rotas_demo/l10n/strings_pt.dart';
import 'package:porto_rotas_demo/widgets/date_time_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const s = SPt();
  final initial = DateTime.now();

  Future<DateTimeChoice? Function()> open(WidgetTester tester) async {
    S.current = s;
    DateTimeChoice? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDateTimeSheet(context,
              initial: initial, mode: ScheduleMode.now),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return () => result;
  }

  testWidgets('"Agora" esconde data e hora; "Chegar às" mostra-as',
      (tester) async {
    final result = await open(tester);
    expect(find.text('Horário'), findsOneWidget);
    expect(find.text(s.date), findsNothing);

    await tester.tap(find.text(s.now));
    await tester.pumpAndSettle();
    expect(find.text('Partir às'), findsOneWidget);
    await tester.tap(find.text('Chegar às').last);
    await tester.pumpAndSettle();
    expect(find.text(s.date), findsOneWidget);
    expect(find.text(s.time), findsOneWidget);

    await tester.tap(find.text(s.apply));
    await tester.pumpAndSettle();
    expect(result()!.mode, ScheduleMode.arriveBy);
    expect(result()!.dateTime.minute, initial.minute);
  });
}
