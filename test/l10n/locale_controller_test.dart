import 'package:porto_rotas_demo/l10n/locale_controller.dart';
import 'package:porto_rotas_demo/l10n/strings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porto_rotas_demo/core/local_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => S.current = S.forCode('pt'));

  test('idioma do sistema: pt-PT, fr, es e en suportados; outros → inglês', () {
    String r(String l, [String? c]) =>
        LocaleController.resolveSystem(Locale(l, c));
    expect(r('pt', 'PT'), 'pt');
    expect(r('pt'), 'pt');
    expect(r('pt', 'BR'), 'en');
    expect(r('fr', 'FR'), 'fr');
    expect(r('fr', 'CA'), 'fr');
    expect(r('es', 'ES'), 'es');
    expect(r('en', 'GB'), 'en');
    expect(r('de', 'DE'), 'en');
    expect(r('zh'), 'en');
  });

  test('por omissão segue o sistema; a escolha fica guardada', () async {
    final store = MemoryStore();
    final c =
        LocaleController(store, systemLocale: () => const Locale('es', 'ES'));
    expect(c.choice, LocaleController.system);
    expect(c.locale, const Locale('es'));
    expect(S.current.code, 'es');

    await c.setChoice('fr');
    expect(S.current.modeBus, 'Bus');
    expect(S.current.options, 'Options');
    expect(S.current.code, 'fr');

    final again =
        LocaleController(store, systemLocale: () => const Locale('es', 'ES'));
    expect(again.choice, 'fr');
    expect(again.locale, const Locale('fr'));
  });

  test('todos os idiomas têm os textos principais', () {
    for (final code in S.nativeNames.keys) {
      final s = S.forCode(code);
      expect(s.code, code);
      expect(s.weekdays, hasLength(7));
      expect(s.months, hasLength(12));
      expect(s.countdown(7), contains('7'));
      expect(s.countdown(65), contains('05'));
    }
    expect(S.forCode('de').code, 'en');
  });
}
