import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../domain/departure.dart';
import '../models/trip.dart';
import '../viewmodels/reminder_controller.dart';
import '../l10n/strings.dart';

/// Ícone do modo de transporte.
IconData modeIcon(String? mode) => switch (mode) {
      'SUBWAY' || 'TRAM' => Icons.subway,
      'RAIL' => Icons.train,
      'FERRY' => Icons.directions_boat,
      _ => Icons.directions_bus,
    };

/// Painel minimizado: percurso e quanto falta para partir o 1.º veículo
/// (não o início a pé), com o sininho do lembrete.
class CollapsedSummary extends StatelessWidget {
  final Trip? trip;
  final String from;
  final String to;
  final DateTime now;
  final DateTime queryDate;
  final VoidCallback onExpand;
  final ValueChanged<Trip> onToggleReminder;

  const CollapsedSummary({
    super.key,
    required this.trip,
    required this.from,
    required this.to,
    required this.now,
    required this.queryDate,
    required this.onExpand,
    required this.onToggleReminder,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trip = this.trip; // local: permite a promoção de tipo (não nulo)
    final leg = trip == null ? null : firstVehicleLeg(trip);
    final dep = leg == null ? null : legDeparture(leg, queryDate);
    final onLine = leg == null
        ? Colors.white
        : (leg.lineColor.computeLuminance() > 0.6
            ? const Color(0xFF0F172A)
            : Colors.white);

    return InkWell(
      onTap: onExpand,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$from → $to',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant)),
            if (leg != null && dep != null) ...[
              const SizedBox(height: 6),
              // "Faltam 7 min para 🚌 907 · 18:30 · Sto. Ovídio"
              Row(
                children: [
                  if (leg.realTime) ...[
                    Icon(Icons.sensors, size: 18, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                  ],
                  Text(countdownText(dep.difference(now)),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: scheme.primary)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(6, 3, 10, 3),
                    decoration: BoxDecoration(
                        color: leg.lineColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(modeIcon(leg.mode), size: 18, color: onLine),
                        const SizedBox(width: 3),
                        Text(leg.lineCode ?? '',
                            style: TextStyle(
                                color: onLine,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${leg.departureTimeToShow}${(leg.fromName ?? '').isNotEmpty ? ' · ${leg.fromName}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurface),
                    ),
                  ),
                  if (trip != null && dep.isAfter(now))
                    ReminderBell(
                        trip: trip, onPressed: () => onToggleReminder(trip)),
                ],
              ),
            ] else if (trip != null) ...[
              const SizedBox(height: 4),
              Text(
                  [trip.departureTimeToShow, trip.totalTripDuration]
                      .whereType<String>()
                      .join(' · '),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: scheme.primary)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sininho do resumo minimizado: aceso quando o lembrete desta rota está ativo.
class ReminderBell extends StatelessWidget {
  final Trip trip;
  final VoidCallback onPressed;
  const ReminderBell({super.key, required this.trip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final on =
        context.select<ReminderController, bool>((r) => r.isActiveFor(trip));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: on ? S.of(context).stopReminder : S.of(context).remindMe,
      style: on
          ? IconButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary)
          : null,
      icon: Icon(on ? Icons.notifications_active : Icons.notifications_none,
          size: 24),
    );
  }
}
