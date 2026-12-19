import 'dart:io';
import 'package:porto_rotas_demo/config/app_config.dart';
import 'package:porto_rotas_demo/config/theme_controller.dart';
import 'package:porto_rotas_demo/core/local_store.dart';
import 'package:porto_rotas_demo/l10n/locale_controller.dart';
import 'package:porto_rotas_demo/l10n/strings.dart';
import 'package:porto_rotas_demo/models/preferences.dart';
import 'package:porto_rotas_demo/services/favorites_service.dart';
import 'package:porto_rotas_demo/widgets/bottom_sheet_prefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('a versão mostrada é a do pubspec.yaml', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        contains('\nversion: ${AppConfig.appVersion}+'));
  });

  testWidgets('a versão fica à esquerda de Guardar, com ligação ao projeto',
      (tester) async {
    final store = MemoryStore();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController(store)),
        ChangeNotifierProvider(create: (_) => LocaleController(store)),
        ChangeNotifierProvider(create: (_) => FavoritesService(store)),
      ],
      child: MaterialApp(
        home: Scaffold(
            body: PreferencesBottomSheet(
                prefs: const AppPreferences(), onSave: (_) {})),
      ),
    ));

    final s = S.current; // idioma do sistema
    final version = find.text(s.version(AppConfig.appVersion));
    expect(s.version('1.0.0'), contains('1.0.0'));
    expect(version, findsOneWidget);
    final v = tester.getCenter(version),
        save = tester.getCenter(find.text(s.save));
    expect(v.dx, lessThan(save.dx));
    expect((v.dy - save.dy).abs(), lessThan(4));
    expect(find.ancestor(of: version, matching: find.byType(TextButton)),
        findsOneWidget);
    expect(AppConfig.projectUrl, 'https://github.com/m00s77/porto-rotas-demo');
  });
}
