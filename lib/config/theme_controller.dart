import 'package:material_ui/material_ui.dart';
import '../core/local_store.dart';

/// Tema escolhido pelo utilizador (Sistema / Claro / Escuro), guardado no dispositivo.
class ThemeController extends ChangeNotifier {
  static const String _key = 'theme_mode';
  final LocalStore _store;

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  ThemeController(this._store)
      : _mode = ThemeMode.values
                .where((m) => m.name == _store.getString(_key))
                .firstOrNull ??
            ThemeMode.system;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _store.setString(_key, mode.name);
  }
}
