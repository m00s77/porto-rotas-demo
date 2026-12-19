import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import '../../models/trip.dart';
import '../l10n/strings.dart';
import 'trip_card.dart' show FareChip;

const Color _highlightColor = Color(0xFFE11D48);

class TripDetailTimeline extends StatelessWidget {
  final Trip trip;
  final int tripIndex;
  final Set<String> expandedStops;
  final ValueChanged<String> onToggleStops;
  final VoidCallback onBack;

  /// Paragem destacada no mapa; tocar numa paragem chama [onStopTap].
  final LatLng? highlighted;
  final ValueChanged<LatLng?> onStopTap;

  /// Abre a navegação a pé (Google Maps) entre dois pontos.
  final void Function(LatLng from, LatLng to) onWalkNavigate;

  const TripDetailTimeline({
    super.key,
    required this.trip,
    required this.tripIndex,
    required this.expandedStops,
    required this.onToggleStops,
    required this.onBack,
    required this.highlighted,
    required this.onStopTap,
    required this.onWalkNavigate,
  });

  static LatLng? _startOf(SubTrip s) =>
      s.passings.firstOrNull?.point ?? s.breakpoints.firstOrNull;
  static LatLng? _endOf(SubTrip s) =>
      s.passings.lastOrNull?.point ?? s.breakpoints.lastOrNull;
  static LatLng? _walkStart(SubTrip s) =>
      s.breakpoints.firstOrNull ?? s.passings.firstOrNull?.point;
  static LatLng? _walkEnd(SubTrip s) =>
      s.breakpoints.lastOrNull ?? s.passings.lastOrNull?.point;

  @override
  Widget build(BuildContext context) {
    final subs = trip.subTrips;
    final endTime =
        trip.arrivalTimeToShow ?? subs.lastOrNull?.arrivalTimeToShow ?? '--:--';
    final endName = subs.lastOrNull?.toName ?? S.of(context).destination;
    final endPoint = subs.isEmpty ? null : _endOf(subs.last);

    final scheme = Theme.of(context).colorScheme;
    // O botão "Voltar às rotas" fica num cabeçalho fixo no ecrã (fora deste scroll).
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 12),
      children: [
        ...subs.asMap().entries.expand((entry) {
          final sIdx = entry.key;
          final sub = entry.value;
          final isWalk = sub.isWalk;
          final passings = sub.passings;
          final inter = passings.length > 2
              ? passings.sublist(1, passings.length - 1)
              : passings;
          final key = '$tripIndex-$sIdx';
          final open = expandedStops.contains(key);
          final isLastSub = sIdx == subs.length - 1;
          final isFirstSub = sIdx == 0;
          final lineColor = isWalk ? scheme.outline : sub.lineColor;
          final onLine = lineColor.computeLuminance() > 0.6
              ? const Color(0xFF0F172A)
              : Colors.white;
          final modeIcon = sub.mode == 'SUBWAY' || sub.mode == 'TRAM'
              ? Icons.tram
              : sub.mode == 'RAIL'
                  ? Icons.train
                  : Icons.directions_bus;

          final prev = isFirstSub ? null : subs[sIdx - 1];
          final next = isLastSub ? null : subs[sIdx + 1];
          final startPoint =
              _startOf(sub) ?? (prev == null ? null : _endOf(prev));
          // Navegação a pé em todos os troços a pé, incluindo nos transbordos.
          final walkFrom =
              _walkStart(sub) ?? (prev == null ? null : _endOf(prev));
          final walkTo =
              _walkEnd(sub) ?? (next == null ? null : _startOf(next));
          final canNavigate = isWalk &&
              walkFrom != null &&
              walkTo != null &&
              walkFrom != walkTo;

          // Transbordo direto entre paragens diferentes: mostra também a saída.
          final alightPoint = prev == null ? null : _endOf(prev);
          final showAlight = prev != null &&
              !prev.isWalk &&
              !isWalk &&
              prev.toName != null &&
              prev.toName != sub.fromName;

          final row = _TimelineRow(
            isWalk: isWalk,
            isFirst: isFirstSub,
            time: sub.departureTimeToShow ?? '',
            fromName: sub.fromName ??
                prev?.toName ??
                (isFirstSub ? S.of(context).origin : S.of(context).stop),
            lineColor: lineColor,
            highlighted: startPoint != null && startPoint == highlighted,
            onTap: startPoint == null ? null : () => onStopTap(startPoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isWalk) ...[
                  Row(
                    children: [
                      Icon(Icons.directions_walk,
                          size: 22, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        '${S.of(context).walk}${sub.distance != null ? ' · ${sub.distance!.round()} m' : ''}',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  if (canNavigate) ...[
                    const SizedBox(height: 6),
                    FilledButton.tonalIcon(
                      onPressed: () => onWalkNavigate(walkFrom, walkTo),
                      icon: const Icon(Icons.navigation, size: 20),
                      label: Text(isLastSub
                          ? S.of(context).walkNavToDest
                          : S.of(context).walkNavToStop),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        textStyle: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ] else ...[
                  // Linha: símbolo do transporte, número da linha e destino.
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: const Color(0xFF1E3A8A),
                        child: Icon(modeIcon, size: 18, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                            color: lineColor,
                            borderRadius: BorderRadius.circular(16)),
                        child: Text(sub.lineCode ?? 'BUS',
                            style: TextStyle(
                                color: onLine,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          sub.headsign ?? sub.toName ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                  if (sub.provider != null) ...[
                    const SizedBox(height: 4),
                    Text(sub.provider!,
                        style: TextStyle(
                            fontSize: 14, color: scheme.onSurfaceVariant)),
                  ],
                  // Tempo real: "● Tempo real · partida 18:30 18:08 +22 min".
                  if (sub.realTime) ...[
                    const SizedBox(height: 4),
                    _RealTimeInfo(sub: sub),
                  ],
                  if (inter.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onToggleStops(key),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(open ? Icons.expand_less : Icons.expand_more,
                                size: 22, color: scheme.primary),
                            Text(S.of(context).stopsCount(inter.length),
                                style: TextStyle(
                                    fontSize: 15,
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                    if (open)
                      ...inter.map((p) {
                        final sel = p.point != null && p.point == highlighted;
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap:
                              p.point == null ? null : () => onStopTap(p.point),
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 6, top: 5, bottom: 5),
                            child: Row(
                              children: [
                                Container(
                                  width: sel ? 12 : 8,
                                  height: sel ? 12 : 8,
                                  margin: EdgeInsets.only(right: sel ? 8 : 10),
                                  decoration: BoxDecoration(
                                      color: sel ? _highlightColor : lineColor,
                                      shape: BoxShape.circle),
                                ),
                                Expanded(
                                  child: Text(p.label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: sel
                                            ? FontWeight.w700
                                            : FontWeight.normal,
                                        color: sel
                                            ? _highlightColor
                                            : scheme.onSurface,
                                      )),
                                ),
                                if (p.isRT)
                                  const Icon(Icons.sensors,
                                      size: 16, color: Colors.green),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ],
              ],
            ),
          );
          return [
            if (showAlight)
              _TimelineRow(
                isWalk: false,
                isFirst: false,
                time: prev.arrivalTimeToShow ?? '',
                fromName: prev.toName!,
                lineColor: Colors.transparent,
                highlighted: alightPoint != null && alightPoint == highlighted,
                onTap:
                    alightPoint == null ? null : () => onStopTap(alightPoint),
                child: const SizedBox.shrink(),
              ),
            row,
          ];
        }),
        // Chegada: ponto cheio, como na partida.
        _TimelineRow(
          isWalk: false,
          isFirst: true,
          time: endTime,
          fromName: endName,
          lineColor: Colors.transparent,
          highlighted: endPoint != null && endPoint == highlighted,
          onTap: endPoint == null ? null : () => onStopTap(endPoint),
          child: const SizedBox.shrink(),
        ),
        if (trip.fareInfo != null) _FareFooter(fare: trip.fareInfo!),
      ],
    );
  }
}

/// Título necessário, preço e alternativas (passe 24 h, passe mensal).
class _FareFooter extends StatelessWidget {
  final Fare fare;
  const _FareFooter({required this.fare});

  static String _eur(double v) => '€${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 13, color: scheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: scheme.outlineVariant, height: 16),
          Text(s.fareTitle, style: muted),
          const SizedBox(height: 6),
          Row(
            children: [
              FareChip(title: fare.title, filled: true),
              const Spacer(),
              if (fare.price != null)
                Text(_eur(fare.price!),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary)),
              if (fare.dayPass != null) ...[
                const SizedBox(width: 10),
                Text('${s.fareDayPass} ${_eur(fare.dayPass!)}', style: muted),
              ],
            ],
          ),
          if (fare.zoneCodes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(s.fareZones(fare.zoneCodes.join(', ')), style: muted),
          ],
          if (fare.monthlyZones != null && fare.monthlyPrice != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                    child: Text(s.fareMonthly(fare.monthlyZones!),
                        style:
                            TextStyle(fontSize: 14, color: scheme.onSurface))),
                Text(_eur(fare.monthlyPrice!),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final bool isWalk;
  final bool isFirst;
  final String time;
  final String fromName;
  final Color lineColor;
  final Widget child;
  final bool highlighted;
  final VoidCallback? onTap;

  const _TimelineRow({
    this.highlighted = false,
    this.onTap,
    required this.isWalk,
    required this.isFirst,
    required this.time,
    required this.fromName,
    required this.lineColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hora alinhada com o nome da paragem (topo da linha).
            SizedBox(
              width: 52,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  time,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 24,
              child: CustomPaint(
                painter: _RailPainter(
                  isWalk: isWalk,
                  isFirst: isFirst,
                  lineColor: lineColor,
                  dotColor: Theme.of(context).colorScheme.primary,
                  holeColor: Theme.of(context).colorScheme.surface,
                ),
                size: const Size(24, double.infinity),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nome da paragem: tocar destaca-a no mapa.
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: onTap,
                    child: Row(
                      children: [
                        if (highlighted) ...[
                          const Icon(Icons.location_searching,
                              size: 18, color: _highlightColor),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(fromName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: highlighted
                                    ? _highlightColor
                                    : Theme.of(context).colorScheme.onSurface,
                              )),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  final bool isWalk;
  final bool isFirst;
  final Color lineColor;
  final Color dotColor;
  final Color holeColor;

  _RailPainter({
    required this.isWalk,
    required this.isFirst,
    required this.lineColor,
    required this.dotColor,
    required this.holeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final paintLine = Paint()
      ..color = lineColor
      ..strokeWidth = isWalk ? 3 : 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (isWalk) {
      const dashHeight = 6.0;
      const gapHeight = 4.0;
      double y = 0;
      while (y < size.height) {
        canvas.drawLine(
            Offset(centerX, y), Offset(centerX, y + dashHeight), paintLine);
        y += dashHeight + gapHeight;
      }
    } else {
      canvas.drawLine(
          Offset(centerX, 0), Offset(centerX, size.height), paintLine);
    }

    const dotRadius = 7.5;
    final dotFillPaint = Paint()..color = dotColor;
    final dotBorderPaint = Paint()
      ..color = dotColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final whitePaint = Paint()..color = holeColor;

    final topY = dotRadius;
    if (isFirst) {
      canvas.drawCircle(Offset(centerX, topY), dotRadius, dotFillPaint);
    } else {
      canvas.drawCircle(Offset(centerX, topY), dotRadius, dotBorderPaint);
      canvas.drawCircle(Offset(centerX, topY), dotRadius - 3, whitePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      true; // cores mudam com o tema
}

/// Linha de tempo real de um troço:
/// "● Tempo real · partida 18:30 ~~18:08~~ +22 min".
class _RealTimeInfo extends StatelessWidget {
  final SubTrip sub;
  const _RealTimeInfo({required this.sub});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
    final late = dark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);
    final delay = sub.delayMinutes;
    final scheduled = sub.scheduledIfChanged;
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(color: green, shape: BoxShape.circle),
            ),
          ),
          TextSpan(
              text: S.of(context).realtime,
              style: TextStyle(color: green, fontWeight: FontWeight.w700)),
          TextSpan(text: '  ·  ${S.of(context).departureLower}  '),
          TextSpan(
            text: sub.departureTimeToShow ?? '',
            style:
                TextStyle(fontWeight: FontWeight.w800, color: scheme.onSurface),
          ),
          if (scheduled != null) ...[
            const TextSpan(text: '  '),
            TextSpan(
                text: scheduled,
                style: const TextStyle(decoration: TextDecoration.lineThrough)),
          ],
          if (delay != 0) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: delay > 0 ? '+$delay min' : '$delay min',
              style: TextStyle(
                  fontWeight: FontWeight.w800, color: delay > 0 ? late : green),
            ),
          ],
        ],
      ),
    );
  }
}
