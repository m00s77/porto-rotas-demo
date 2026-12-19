import 'package:porto_rotas_demo/l10n/strings.dart';
import 'package:porto_rotas_demo/l10n/strings_pt.dart';
import 'package:porto_rotas_demo/widgets/favorites_sheet.dart';
import 'package:porto_rotas_demo/widgets/search_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../support.dart';

void main() {
  const s = SPt();

  testWidgets('a estrela oferece guardar o ponto, mesmo sem favoritos',
      (tester) async {
    S.current = s;
    final text = TextEditingController(text: 'Ponto no mapa (41.1, -8.6)');
    addTearDown(text.dispose);
    String? name;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => SearchField(
            controller: text,
            hint: 'Origem',
            iconColor: Colors.blue,
            suggestions: const [],
            onChanged: (_) {},
            onSelect: (_) {},
            onClear: () {},
            favorites: const [],
            isFavorite: (_) => false,
            onToggleFavorite: (_) {},
            onSavePoint: () async => name = await showPlaceNameDialog(
                context, place('Ponto', 41.1, -8.6),
                title: s.savePoint, empty: true),
          ),
        ),
      ),
    ));
    await tester.tap(find.byTooltip(s.favorites));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.savePoint));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Casa');
    await tester.tap(find.text(s.save));
    await tester.pumpAndSettle();
    expect(name, 'Casa');
    expect(find.text(s.savePoint), findsNothing);
  });
}
