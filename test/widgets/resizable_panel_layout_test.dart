import 'package:porto_rotas_demo/widgets/resizable_panel_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const screen = 900.0;
  late int mapTaps, resized;

  Future<void> pump(WidgetTester tester, {required bool detail}) async {
    tester.view.physicalSize = const Size(400, screen);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ResizablePanelLayout(
          detail: detail,
          onResized: () => resized++,
          map: GestureDetector(
              behavior: HitTestBehavior.opaque, onTap: () => mapTaps++),
          collapsedContent: const SizedBox(height: 60, child: Text('resumo')),
          content: detail
              ? ListView(children: const [SizedBox(height: 2000)])
              : const SingleChildScrollView(
                  child: SizedBox(height: 400, child: Text('lista'))),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester) =>
      tester.getTopLeft(find.byType(SafeArea).last).dy; // topo do painel

  Future<void> drag(WidgetTester tester, double dy) async {
    await tester.timedDragFrom(Offset(200, top(tester) + 14), Offset(0, dy),
        const Duration(seconds: 2)); // lento: conta a posição, não o gesto
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  setUp(() => mapTaps = resized = 0);

  testWidgets('listagem: só minimizado ou altura por omissão', (tester) async {
    await pump(tester, detail: false);
    expect(top(tester), screen - 428);
    await drag(tester, -200); // já está na altura máxima
    expect(top(tester), screen - 428);
    await drag(tester, 200);
    expect(find.text('resumo'), findsOneWidget);
    expect(top(tester), screen - 88);
    await tester.pump(const Duration(milliseconds: 300));
    expect(resized, 1);
    await drag(tester, -100);
    expect(find.text('lista'), findsOneWidget);
    expect(top(tester), screen - 428);
  });

  testWidgets('detalhe: minimizado, meio ecrã e 2/3', (tester) async {
    await pump(tester, detail: true);
    expect(top(tester), closeTo(450, 1));
    await drag(tester, -120);
    expect(top(tester), closeTo(300, 1));
    await drag(tester, 130);
    expect(top(tester), closeTo(450, 1));
    await drag(tester, 350);
    expect(top(tester), screen - 88);
    // Fora do detalhe não há 2/3.
    await drag(tester, -600);
    expect(top(tester), closeTo(300, 1));
    await pump(tester, detail: false);
    expect(top(tester), screen - 428);
  });

  testWidgets('gesto rápido passa à altura seguinte', (tester) async {
    await pump(tester, detail: true);
    // 100 px devagar não chegam para minimizar; depressa, sim.
    await drag(tester, 100);
    expect(top(tester), closeTo(450, 1));
    await tester.flingFrom(
        Offset(200, top(tester) + 14), const Offset(0, 100), 1000);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(top(tester), screen - 88);
  });

  testWidgets('tocar na pega ou junto a ela não muda nada nem toca no mapa',
      (tester) async {
    await pump(tester, detail: false);
    final y = top(tester);
    await tester.tapAt(Offset(200, y + 14));
    await tester.tapAt(Offset(200, y - 8));
    await tester.pumpAndSettle();
    expect(top(tester), y);
    expect(mapTaps, 0);
    await tester.tapAt(Offset(200, y - 60));
    expect(mapTaps, 1);
    // A faixa junto à borda também arrasta.
    await tester.dragFrom(Offset(200, y - 8), const Offset(0, 200));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('resumo'), findsOneWidget);
  });
}
