import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../../config/theme_controller.dart';
import '../../models/preferences.dart';
import '../../services/favorites_service.dart';
import 'favorites_sheet.dart';
import 'flag_icon.dart';
import '../../l10n/strings.dart';
import '../../l10n/locale_controller.dart';

Map<ThemeMode, String> _themeLabels(S s) => {
      ThemeMode.system: s.themeSystem,
      ThemeMode.light: s.themeLight,
      ThemeMode.dark: s.themeDark,
    };

/// Modos de transporte disponíveis (valor da API → rótulo).
Map<String, String> _modeLabels(S s) => {
      'WALK': s.walk,
      'TRANSIT': s.modeTransit,
      'BUS': s.modeBus,
      'SUBWAY': s.modeSubway,
      'RAIL': s.modeRail,
    };

Map<String, String> _optimizeLabels(S s) => {
      'fastest': s.optFastest,
      'fewertransfers': s.optFewerTransfers,
      'leastwalking': s.optLeastWalking,
      'greenways': s.optGreenways,
    };

const _optimizeKeys = {
  'fastest',
  'fewertransfers',
  'leastwalking',
  'greenways'
};

/// Idioma: "Sistema (Português)" e os idiomas no nome nativo.
Map<String, String> _languageLabels(S s, String systemCode) => {
      LocaleController.system:
          '${s.languageSystem} (${S.nativeNames[systemCode]})',
      ...S.nativeNames,
    };

/// Bandeira (ou telemóvel, para "Sistema") antes do nome do idioma.
final Map<String, Widget> _languageIcons = {
  LocaleController.system: const Icon(Icons.smartphone, size: 20),
  for (final code in S.nativeNames.keys) code: FlagIcon(code),
};

const List<int> _walkOptions = [250, 500, 750, 1000, 1500, 2000, 3000];

class PreferencesBottomSheet extends StatefulWidget {
  final AppPreferences prefs;
  final ValueChanged<AppPreferences> onSave;

  const PreferencesBottomSheet(
      {super.key, required this.prefs, required this.onSave});

  @override
  State<PreferencesBottomSheet> createState() => _PreferencesBottomSheetState();
}

class _PreferencesBottomSheetState extends State<PreferencesBottomSheet> {
  late String _optimize = _optimizeKeys.contains(widget.prefs.optimize)
      ? widget.prefs.optimize
      : 'fastest';
  late int _maxWalk = widget.prefs.maxWalk;
  late final Set<String> _modes = Set.of(widget.prefs.modes);

  List<int> get _walkValues => {..._walkOptions, _maxWalk}.toList()..sort();

  String _modesSummary(S s) {
    if (_modes.isEmpty) return s.none;
    return _modeLabels(s)
        .entries
        .where((e) => _modes.contains(e.key))
        .map((e) => e.value)
        .join(', ');
  }

  void _save() {
    widget.onSave(AppPreferences(
        arriveBy: widget.prefs.arriveBy, // escolhido em "Horário"
        optimize: _optimize,
        maxWalk: _maxWalk,
        modes: _modes));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final scheme = Theme.of(context).colorScheme;
    final themeCtrl = context.watch<ThemeController>();
    final favCount = context.watch<FavoritesService>().items.length;
    final localeCtrl = context.watch<LocaleController>();
    final s = S.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabeçalho: ícone + título à esquerda, X à direita.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  Icon(Icons.tune, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.options,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: s.close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                children: [
                  _OptionRow(
                    icon: Icons.directions_transit,
                    label: s.transport,
                    child: _ModesDropdown(
                      selected: _modes,
                      summary: _modesSummary(s),
                      onToggle: (m, sel) => setState(
                          () => sel ? _modes.add(m) : _modes.remove(m)),
                    ),
                  ),
                  _OptionRow(
                    icon: Icons.directions_walk,
                    label: s.walkRadius,
                    child: _Dropdown<int>(
                      value: _maxWalk,
                      items: {
                        for (final m in _walkValues)
                          m: m >= 1000
                              ? '${(m / 1000).toStringAsFixed(m % 1000 == 0 ? 0 : 1)} km'
                              : '$m m'
                      },
                      onChanged: (v) => setState(() => _maxWalk = v),
                    ),
                  ),
                  _OptionRow(
                    icon: Icons.star_outline_rounded,
                    label: s.favorites,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        alignment: Alignment.centerLeft,
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      onPressed: () => showFavoritesSheet(context),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: Text(s.favoritesManage(favCount)),
                    ),
                  ),
                  _OptionRow(
                    icon: Icons.contrast,
                    label: s.theme,
                    child: _Dropdown<ThemeMode>(
                      value: themeCtrl.mode,
                      items: _themeLabels(s),
                      onChanged: themeCtrl.setMode, // aplica-se de imediato
                    ),
                  ),
                  _OptionRow(
                    icon: Icons.language,
                    label: s.language,
                    child: _Dropdown<String>(
                      // A chave muda com o idioma para reconstruir os rótulos.
                      key: ValueKey('lang-${s.code}'),
                      value: localeCtrl.choice,
                      items: _languageLabels(
                          s,
                          LocaleController.resolveSystem(
                              View.of(context).platformDispatcher.locale)),
                      leading: _languageIcons,
                      onChanged: localeCtrl.setChoice, // aplica-se de imediato
                    ),
                  ),
                  _OptionRow(
                    icon: Icons.flag_outlined,
                    label: s.priority,
                    child: _Dropdown<String>(
                      value: _optimize,
                      items: _optimizeLabels(s),
                      onChanged: (v) => setState(() => _optimize = v),
                    ),
                  ),
                ],
              ),
            ),
            // Versão à esquerda; Guardar à direita, sem ocupar a largura toda.
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 20, 20),
              child: Row(children: [
                const Expanded(
                  child: Align(
                      alignment: Alignment.centerLeft, child: _VersionLink()),
                ),
                FilledButton.icon(
                  onPressed: _modes.isEmpty ? null : _save,
                  icon: const Icon(Icons.check),
                  label: Text(s.save),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(140, 48),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Versão 1.0.0", com ligação para a página do projeto.
class _VersionLink extends StatelessWidget {
  const _VersionLink();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      onPressed: () => launchUrl(Uri.parse(AppConfig.projectUrl),
          mode: LaunchMode.externalApplication),
      child: Text(
        S.of(context).version(AppConfig.appVersion),
        overflow: TextOverflow.ellipsis,
        style:
            const TextStyle(fontSize: 14, decoration: TextDecoration.underline),
      ),
    );
  }
}

/// Uma linha: ícone + rótulo à esquerda, controlo à direita.
class _OptionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;

  const _OptionRow(
      {required this.icon, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 22, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface)),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

InputDecoration _fieldDecoration() => InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );

TextStyle _fieldText(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Theme.of(context).colorScheme.onSurface);

class _Dropdown<T> extends StatelessWidget {
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  /// Ícone opcional antes do texto de cada opção.
  final Map<T, Widget>? leading;

  const _Dropdown(
      {super.key,
      required this.value,
      required this.items,
      required this.onChanged,
      this.leading});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: _fieldDecoration(),
      dropdownColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      style: _fieldText(context),
      borderRadius: BorderRadius.circular(12),
      items: [
        for (final e in items.entries)
          DropdownMenuItem<T>(
              value: e.key,
              child: leading?[e.key] == null
                  ? Text(e.value, overflow: TextOverflow.ellipsis)
                  : Row(children: [
                      leading![e.key]!,
                      const SizedBox(width: 10),
                      Flexible(
                          child:
                              Text(e.value, overflow: TextOverflow.ellipsis)),
                    ])),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

/// Dropdown de seleção múltipla: o menu fica aberto enquanto se marcam opções.
class _ModesDropdown extends StatelessWidget {
  final Set<String> selected;
  final String summary;
  final void Function(String mode, bool selected) onToggle;

  const _ModesDropdown(
      {required this.selected, required this.summary, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        for (final e in _modeLabels(S.of(context)).entries)
          CheckboxMenuButton(
            value: selected.contains(e.key),
            closeOnActivate: false,
            onChanged: (v) => onToggle(e.key, v ?? false),
            child: Text(e.value, style: _fieldText(context)),
          ),
      ],
      builder: (context, controller, _) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        child: InputDecorator(
          decoration: _fieldDecoration().copyWith(
            suffixIcon: const Icon(Icons.arrow_drop_down),
            errorText: selected.isEmpty ? S.of(context).pickAtLeastOne : null,
          ),
          child: Text(summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _fieldText(context)),
        ),
      ),
    );
  }
}
