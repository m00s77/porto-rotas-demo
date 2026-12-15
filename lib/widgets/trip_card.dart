import 'package:material_ui/material_ui.dart';
import '../models/trip.dart';
import '../l10n/strings.dart';

/// Cor de texto legível sobre [bg].
Color onColor(Color bg) =>
    bg.computeLuminance() > 0.6 ? const Color(0xFF0F172A) : Colors.white;

/// Cartão de uma rota na lista de resultados.
class TripCard extends StatelessWidget {
  final Trip trip;
  final bool selected;
  final VoidCallback onTap;
  const TripCard(
      {super.key,
      required this.trip,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subs = trip.subTrips;
    final dep = trip.departureTimeToShow ??
        subs.firstOrNull?.departureTimeToShow ??
        '--:--';
    final arr =
        trip.arrivalTimeToShow ?? subs.lastOrNull?.arrivalTimeToShow ?? '--:--';

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: selected
          ? scheme.primaryContainer.withValues(alpha: isDark ? 0.35 : 0.45)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Linha 1: horas (esquerda) e duração (direita).
              Row(
                children: [
                  Expanded(
                    child: Text('$dep → $arr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface)),
                  ),
                  if (trip.hasRealTime)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.sensors, size: 20, color: Colors.green),
                    ),
                  Text(trip.totalTripDuration ?? '',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: scheme.primary)),
                ],
              ),
              const SizedBox(height: 8),
              // Linha 2: troços (linha única com scroll lateral) e transbordos.
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < subs.length; i++) ...[
                            if (i > 0)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: Icon(Icons.chevron_right,
                                    size: 18, color: scheme.outline),
                              ),
                            if (subs[i].isWalk)
                              const CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(0xFF838A99),
                                child: Icon(Icons.directions_walk,
                                    size: 19, color: Colors.white),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: subs[i].lineColor,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      subs[i].mode == 'SUBWAY' ||
                                              subs[i].mode == 'TRAM'
                                          ? Icons.tram
                                          : subs[i].mode == 'RAIL'
                                              ? Icons.train
                                              : Icons.directions_bus,
                                      size: 16,
                                      color: onColor(subs[i].lineColor),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(subs[i].lineCode ?? 'BUS',
                                        style: TextStyle(
                                            color: onColor(subs[i].lineColor),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15)),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (trip.fareInfo != null) ...[
                    FareChip(title: trip.fareInfo!.title),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    trip.changes == 0
                        ? S.of(context).direct
                        : S.of(context).transfersShort(trip.changes),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequena com o título de transporte (ex.: "Z2").
class FareChip extends StatelessWidget {
  final String title;
  final bool filled;
  const FareChip({super.key, required this.title, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: filled ? 10 : 8, vertical: filled ? 5 : 3),
      decoration: BoxDecoration(
          color: filled ? scheme.primary : scheme.primaryContainer,
          borderRadius: BorderRadius.circular(filled ? 8 : 6)),
      child: Text(title,
          style: TextStyle(
              fontSize: filled ? 15 : 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
              color: filled ? scheme.onPrimary : scheme.onPrimaryContainer)),
    );
  }
}
