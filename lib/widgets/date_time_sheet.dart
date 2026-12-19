import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/strings.dart';

enum ScheduleMode { now, departAt, arriveBy }

/// Resultado do seletor; em [ScheduleMode.now] a data e hora não contam.
typedef DateTimeChoice = ({ScheduleMode mode, DateTime dateTime});

/// Modal "Horário": agora, partir às ou chegar às, com um date picker (limitado aos próximos [days] dias)
/// e um time picker (24h). Cores do tema, por isso funciona em claro/escuro.
Future<DateTimeChoice?> showDateTimeSheet(BuildContext context,
    {required DateTime initial, required ScheduleMode mode, int days = 15}) {
  return showModalBottomSheet<DateTimeChoice>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _DateTimeSheet(initial: initial, mode: mode, days: days),
  );
}

class _DateTimeSheet extends StatefulWidget {
  final DateTime initial;
  final ScheduleMode mode;
  final int days;
  const _DateTimeSheet(
      {required this.initial, required this.mode, required this.days});

  @override
  State<_DateTimeSheet> createState() => _DateTimeSheetState();
}

class _DateTimeSheetState extends State<_DateTimeSheet> {
  late final DateTime _first = DateUtils.dateOnly(DateTime.now());
  late final DateTime _last = _first.add(Duration(days: widget.days - 1));
  late ScheduleMode _mode = widget.mode;
  late DateTime _date = _clampDate(DateUtils.dateOnly(widget.initial));
  late TimeOfDay _time = TimeOfDay.fromDateTime(widget.initial);

  DateTime _clampDate(DateTime d) =>
      d.isBefore(_first) ? _first : (d.isAfter(_last) ? _last : d);

  String get _dateLabel {
    final s = S.of(context);
    final diff = _date.difference(_first).inDays;
    final prefix = diff == 0
        ? s.today
        : diff == 1
            ? s.tomorrow
            : s.weekdays[_date.weekday - 1];
    return '$prefix, ${_date.day} ${s.months[_date.month - 1]}';
  }

  String get _timeLabel =>
      '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  /// Calendário sem o cabeçalho com a data: tocar num dia escolhe-o e fecha.
  Future<void> _pickDate() async {
    final d = await showDialog<DateTime>(
      context: context,
      builder: (ctx) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CalendarDatePicker(
              initialDate: _date,
              firstDate: _first,
              lastDate: _last, // só os próximos dias
              onDateChanged: (v) => Navigator.pop(ctx, v),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(S.of(context).cancel)),
              ),
            ),
          ],
        ),
      ),
    );
    if (d != null) setState(() => _date = d);
  }

  /// Hora só em formato digital: rodas de horas e minutos (24h), com scroll.
  Future<void> _pickTime() async {
    var picked = DateTime(2000, 1, 1, _time.hour, _time.minute);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Text(S.of(context).time),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          content: SizedBox(
            width: 280,
            height: 230,
            child: CupertinoTheme(
              data: CupertinoThemeData(
                brightness: theme.brightness,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                initialDateTime: picked,
                itemExtent: 50,
                // Faixa da hora escolhida mais escura (cor da marca), bem visível.
                selectionOverlayBuilder: (ctx,
                        {required columnCount, required selectedIndex}) =>
                    CupertinoPickerDefaultSelectionOverlay(
                  background: theme.colorScheme.primary.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.45 : 0.22),
                  capStartEdge: selectedIndex == 0,
                  capEndEdge: selectedIndex == columnCount - 1,
                ),
                onDateTimeChanged: (t) => picked = t,
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(S.of(context).cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('OK')),
          ],
        );
      },
    );
    if (ok == true) {
      setState(
          () => _time = TimeOfDay(hour: picked.hour, minute: picked.minute));
    }
  }

  void _apply() {
    Navigator.pop<DateTimeChoice>(
      context,
      (
        mode: _mode,
        dateTime: DateTime(
            _date.year, _date.month, _date.day, _time.hour, _time.minute)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
            child: Row(
              children: [
                Icon(Icons.schedule, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.schedule,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface)),
                ),
                IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: S.of(context).close,
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: DropdownButtonFormField<ScheduleMode>(
                    initialValue: _mode,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    dropdownColor: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface),
                    items: [
                      for (final (mode, label) in [
                        (ScheduleMode.now, s.now),
                        (ScheduleMode.departAt, s.departAt),
                        (ScheduleMode.arriveBy, s.arriveBy),
                      ])
                        DropdownMenuItem(value: mode, child: Text(label)),
                    ],
                    onChanged: (m) => setState(() => _mode = m ?? _mode),
                  ),
                ),
                // Em "Agora" não há data nem hora para escolher.
                if (_mode != ScheduleMode.now) ...[
                  _PickerRow(
                      icon: Icons.calendar_today,
                      label: s.date,
                      value: _dateLabel,
                      onTap: _pickDate),
                  _PickerRow(
                      icon: Icons.access_time,
                      label: s.time,
                      value: _timeLabel,
                      onTap: _pickTime),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _apply,
                icon: const Icon(Icons.check),
                label: Text(s.apply),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(140, 48),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha "rótulo à esquerda, campo à direita" que abre um picker ao tocar.
class _PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PickerRow(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onTap});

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
            width: 80,
            child: Text(label,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface)),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: InputDecorator(
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                child: Text(value,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
