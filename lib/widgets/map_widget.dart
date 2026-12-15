import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import '../services/cached_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import '../../models/trip.dart';
import '../l10n/strings.dart';


class MapWidget extends StatelessWidget {
  final MapController mapController;
  final LatLng? origin;
  final LatLng? destination;
  final Trip? activeTrip;

  /// Paragem tocada no detalhe: círculo maior, preenchido a vermelho.
  final LatLng? highlightedStop;
  final VoidCallback onFitBounds;
  final Function(LatLng) onTap;

  /// Toque numa paragem da rota no mapa (destaca-a como na lista).
  final ValueChanged<LatLng>? onStopTap;

  const MapWidget({
    super.key,
    required this.mapController,
    required this.origin,
    required this.destination,
    required this.activeTrip,
    this.highlightedStop,
    required this.onFitBounds,
    required this.onTap,
    this.onStopTap,
  });

  List<Polyline> _buildPolylines(Trip? trip) {
    if (trip == null) return [];
    final polys = <Polyline>[];
    for (final sub in trip.subTrips) {
      final pts = sub.breakpoints;
      if (pts.length > 1) {
        polys.add(Polyline(
          points: pts,
          strokeWidth: sub.isWalk ? 4 : 6,
          color: sub.isWalk ? const Color(0xFF0066CC) : sub.lineColor,
          pattern: sub.isWalk
              ? const StrokePattern.dotted()
              : const StrokePattern.solid(),
        ));
      }
    }
    return polys;
  }

  /// Paragens dos troços de transporte da rota ativa (os troços a pé não têm paragens).
  List<Marker> _buildStopMarkers(Trip? trip) {
    if (trip == null) return [];
    final markers = <Marker>[];
    for (final sub in trip.subTrips) {
      if (sub.isWalk) continue;
      final stops = sub.passings.where((p) => p.point != null).toList();
      for (var i = 0; i < stops.length; i++) {
        final stop = stops[i];
        final isEnd = i == 0 || i == stops.length - 1;
        final size = isEnd ? 18.0 : 12.0;
        markers.add(Marker(
          point: stop.point!,
          width: size + 8,
          height: size + 8,
          child: Tooltip(
            message: [
              stop.name,
              if (sub.lineCode != null) S.current.line(sub.lineCode!)
            ].join(' · '),
            triggerMode: TooltipTriggerMode.tap,
            onTriggered: () => onStopTap?.call(stop.point!),
            preferBelow: false,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: isEnd ? sub.lineColor : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isEnd ? Colors.white : sub.lineColor,
                      width: isEnd ? 3 : 2.5),
                  boxShadow: const [
                    BoxShadow(blurRadius: 2, color: Colors.black26)
                  ],
                ),
              ),
            ),
          ),
        ));
      }
    }
    return markers;
  }

  Widget _buildTileLayer(BuildContext context) {
    // Mapa do OpenStreetMap (sem chave); no modo escuro fica um pouco menos
    // brilhante, para não encandear.
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.transports.route_planner.demo',
      tileProvider: CachedTileProvider(), // tiles guardados em disco
      tileBuilder: dark
          ? (context, tile, _) =>
              ColorFiltered(colorFilter: _dimFilter, child: tile)
          : null,
      maxZoom: 19,
    );
  }

  /// Escurece ~20% e baixa um pouco a saturação (cores continuam legíveis).
  static const _dimFilter = ColorFilter.matrix(<double>[
    0.74, 0.06, 0.02, 0, 0, //
    0.04, 0.76, 0.02, 0, 0, //
    0.04, 0.06, 0.72, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  /// Marcador de mapa (pino) com a ponta exatamente no ponto.
  static Marker _pinMarker(LatLng point, Color color) => Marker(
        point: point,
        width: 46,
        height: 46,
        alignment: Alignment
            .topCenter, // o fundo do widget (ponta do pino) fica no ponto
        child: Icon(
          Icons.location_on,
          size: 46,
          color: color,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black38, offset: Offset(0, 1))
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[..._buildStopMarkers(activeTrip)];
    // O mapa é claro nos dois modos: as mesmas cores dos pinos.
    if (origin != null) {
      markers.add(_pinMarker(origin!, const Color(0xFF163A8A)));
    }
    if (destination != null) {
      markers.add(_pinMarker(destination!, const Color(0xFFE11D48)));
    }
    if (highlightedStop != null) {
      markers.add(Marker(
        point: highlightedStop!,
        width: 34,
        height: 34,
        // Não tapa a paragem: o 2.º toque chega ao marcador e desliga o destaque.
        child: IgnorePointer(
            child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE11D48),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3.5),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black45)],
          ),
        )),
      ));
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: const LatLng(41.125, -8.615),
            initialZoom: 13,
            onTap: (_, p) => onTap(p),
            interactionOptions:
                const InteractionOptions(flags: ~InteractiveFlag.rotate),
          ),
          children: [
            _buildTileLayer(context),
            PolylineLayer(polylines: _buildPolylines(activeTrip)),
            MarkerLayer(markers: markers),
            const _MapAttribution(),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _DemoBadge(),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: onFitBounds,
                  icon: const Icon(Icons.fit_screen, size: 20),
                  tooltip: S.of(context).fitRoute,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Créditos do mapa: só um "©" discreto; ao tocar expande o texto completo
/// (e volta a recolher ao tocar outra vez).
class _MapAttribution extends StatefulWidget {
  const _MapAttribution();

  @override
  State<_MapAttribution> createState() => _MapAttributionState();
}

class _MapAttributionState extends State<_MapAttribution> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: (dark ? Colors.black : Colors.white).withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: _expanded ? 8 : 6, vertical: 3),
                child: Text(
                  _expanded
                      ? '© OpenStreetMap contributors'
                      : '©',
                  style: TextStyle(
                      fontSize: _expanded ? 11 : 13,
                      fontWeight: FontWeight.w600,
                      color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso de que os dados são fictícios (versão de demonstração).
class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(S.of(context).demoBadge,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onTertiaryContainer)),
    );
  }
}
