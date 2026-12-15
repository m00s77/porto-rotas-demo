import 'package:flutter/widgets.dart';
import '../core/local_store.dart';
import 'strings.dart';

/// Idioma escolhido nas Opções ('system' ou um código de [S.nativeNames]).
/// "Sistema" usa o idioma do telemóvel se for português europeu, francês,
/// espanhol ou inglês; qualquer outro passa a inglês.
class LocaleController extends ChangeNotifier with WidgetsBindingObserver {
  static const String _key = 'app_language';
  static const String system = 'system';

  final LocalStore _store;
  final Locale Function() _systemLocale;

  String _choice;
  String get choice => _choice;

  LocaleController(this._store, {Locale Function()? systemLocale})
      : _systemLocale = systemLocale ??
            (() => WidgetsBinding.instance.platformDispatcher.locale),
        _choice = _valid(_store.getString(_key)) {
    S.current = S.forCode(code);
    WidgetsBinding.instance.addObserver(this);
  }

  static String _valid(String? v) =>
      v != null && S.nativeNames.containsKey(v) ? v : system;

  /// Idioma do sistema mapeado para um suportado.
  static String resolveSystem(Locale l) => switch (l.languageCode) {
        'pt'
            when l.countryCode == null ||
                l.countryCode!.isEmpty ||
                l.countryCode == 'PT' =>
          'pt',
        'fr' || 'es' || 'en' => l.languageCode,
        _ => 'en',
      };

  /// Código efetivo em uso.
  String get code =>
      _choice == system ? resolveSystem(_systemLocale()) : _choice;

  Locale get locale => code == 'pt' ? const Locale('pt', 'PT') : Locale(code);

  static const supportedLocales = [
    Locale('pt', 'PT'),
    Locale('en'),
    Locale('fr'),
    Locale('es'),
  ];

  Future<void> setChoice(String choice) async {
    choice = _valid(choice);
    if (choice == _choice) return;
    _choice = choice;
    S.current = S.forCode(code);
    notifyListeners();
    await _store.setString(_key, choice);
  }

  /// O utilizador mudou o idioma do telemóvel com a app aberta.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (_choice != system) return;
    S.current = S.forCode(code);
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
