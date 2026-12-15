import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';
import '../../models/trip.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/planner_viewmodel.dart';
import '../../viewmodels/place_search_controller.dart';
import '../../viewmodels/reminder_controller.dart';
import '../../data/trip_repository.dart';
import '../../services/clock_service.dart';
import '../../widgets/map_widget.dart';
import '../../widgets/search_field.dart';
import '../../widgets/trip_detail_timeline.dart';
import '../../widgets/bottom_sheet_prefs.dart';
import '../../widgets/date_time_sheet.dart';
import '../../services/favorites_service.dart';
import '../../services/trip_share.dart';
import '../../widgets/collapsed_summary.dart';
import '../../widgets/swap_button.dart';
import '../../widgets/trip_card.dart';
import '../l10n/strings.dart';

part 'planner_share.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> with _PlannerShare {
  /// Rotas visíveis antes de ser preciso fazer scroll.
  static const int _visibleTrips = 3;
  static const double _tripItemExtent = 100;

  // Cores vêm do tema (claro/escuro).
  ColorScheme get _scheme => Theme.of(context).colorScheme;
  Color get _textStrong => _scheme.onSurface;
  Color get _textMuted => _scheme.onSurfaceVariant;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _originColor =>
      _isDark ? const Color(0xFF7FA6FF) : const Color(0xFF163A8A);
  Color get _destColor =>
      _isDark ? const Color(0xFFFF6B8B) : const Color(0xFFE11D48);

  // A Scrollbar sempre visível precisa de um ScrollController próprio.
  final ScrollController _tripsScroll = ScrollController();

  @override
  void dispose() {
    _tripsScroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // A origem começa sempre na posição atual.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PlannerViewModel>().useMyLocation();
    });
  }

  bool _collapsed = false;

  void _setCollapsed(PlannerViewModel vm, bool value) {
    if (_collapsed == value) return;
    FocusScope.of(context).unfocus();
    setState(() => _collapsed = value);
    // O mapa muda de tamanho com o painel: voltar a enquadrar a rota no fim da animação.
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) vm.fitRoute();
    });
  }

  Future<void> _pickDateTime(PlannerViewModel vm) async {
    final choice = await showDateTimeSheet(context, initial: vm.queryDateTime);
    if (choice == null) return;
    if (choice.now) {
      vm.resetToNow();
    } else {
      vm.updateDateTime(choice.dateTime!);
    }
  }

  PlannerViewModel get _vm => context.read<PlannerViewModel>();

  @override
  Widget build(BuildContext context) {
    // Só estas duas coisas mudam a estrutura do ecrã; o resto é redesenhado
    // por zonas (Selector/ListenableBuilder), sem tocar no mapa nem nas listas.
    final vm = _vm;
    final showDetail =
        context.select<PlannerViewModel, bool>((v) => v.showDetail);
    final hasTrip =
        context.select<PlannerViewModel, bool>((v) => v.activeTrip != null);

    // O mapa é claro nos dois temas: ícones escuros na barra de estado; a barra
    // de navegação acompanha o painel (claro ou escuro).
    final darkTheme = Theme.of(context).brightness == Brightness.dark;
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android
      statusBarBrightness: Brightness.light, // iOS
      systemNavigationBarColor: Theme.of(context).colorScheme.surface,
      systemNavigationBarIconBrightness:
          darkTheme ? Brightness.light : Brightness.dark,
    );

    // Gesto/botão "voltar" do Android: no detalhe, volta à lista em vez de sair.
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: PopScope(
          canPop: !showDetail,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && showDetail) vm.backToList();
          },
          child: Scaffold(
            body: LayoutBuilder(
              builder: (context, constraints) {
                // Com o detalhe de uma rota aberto, o painel nunca passa de 50% do ecrã.
                final inDetail = showDetail && hasTrip && !_collapsed;
                final maxPanel = constraints.maxHeight * (inDetail ? 0.5 : 0.7);
                return Column(
                  children: [
                    Expanded(
                      child: RepaintBoundary(
                        key: _mapKey,
                        child: Selector<PlannerViewModel,
                            (LatLng?, LatLng?, Trip?, LatLng?)>(
                          selector: (_, v) => (
                            v.origin,
                            v.destination,
                            v.activeTrip,
                            v.showDetail ? v.highlightedStop : null
                          ),
                          builder: (_, m, __) => MapWidget(
                            mapController: vm.camera.controller,
                            origin: m.$1,
                            destination: m.$2,
                            activeTrip: m.$3,
                            highlightedStop: m.$4,
                            onFitBounds: vm.fitRoute,
                            onTap: vm.onMapTap,
                            onStopTap: vm.tapMapStop,
                          ),
                        ),
                      ),
                    ),
                    // Painel inferior: ocupa só a altura do conteúdo (até 70% do ecrã).
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxPanel),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _scheme.surface,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24)),
                          boxShadow: const [
                            BoxShadow(blurRadius: 12, color: Colors.black26)
                          ],
                        ),
                        child: SafeArea(
                          top: false,
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            alignment: Alignment.topCenter,
                            child: inDetail
                                // Detalhe: cabeçalho fixo + percurso com scroll próprio.
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildHandle(vm),
                                      Selector<PlannerViewModel, Trip?>(
                                        selector: (_, v) => v.activeTrip,
                                        builder: (_, trip, __) => trip == null
                                            ? const SizedBox.shrink()
                                            : _buildDetailHeader(vm, trip),
                                      ),
                                      Flexible(
                                        child: Selector<PlannerViewModel,
                                            (Trip?, int, Set<String>, LatLng?)>(
                                          selector: (_, v) => (
                                            v.activeTrip,
                                            v.selectedTripIndex,
                                            v.expandedStops,
                                            v.highlightedStop
                                          ),
                                          builder: (_, d, __) => d.$1 == null
                                              ? const SizedBox.shrink()
                                              : TripDetailTimeline(
                                                  trip: d.$1!,
                                                  tripIndex: d.$2,
                                                  expandedStops: d.$3,
                                                  onToggleStops: vm.toggleStops,
                                                  onBack: vm.backToList,
                                                  highlighted: d.$4,
                                                  onStopTap: vm.highlightStop,
                                                  onWalkNavigate:
                                                      _openWalkNavigation,
                                                ),
                                        ),
                                      ),
                                    ],
                                  )
                                : SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildHandle(vm),
                                        if (_collapsed)
                                          _buildCollapsedSummary(vm)
                                        else ...[
                                          _buildSearch(vm),
                                          _buildOptionsRow(vm),
                                          _buildResults(vm),
                                        ],
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ));
  }

  Widget _buildSearch(PlannerViewModel vm) {
    final favs = context.watch<FavoritesService>();
    Widget field({
      required PlaceSearchController ctrl,
      required String hint,
      required Color color,
      required bool isOrigin,
      required VoidCallback onClear,
      bool locating = false,
      VoidCallback? onMyLocation,
    }) =>
        ListenableBuilder(
          listenable: ctrl,
          builder: (_, __) => SearchField(
            controller: ctrl.text,
            hint: hint,
            iconColor: color,
            suggestions: ctrl.suggestions,
            onChanged: ctrl.onChanged,
            onSelect: (p) => vm.selectPlace(p, isOrigin),
            onClear: onClear,
            onMyLocation: onMyLocation,
            locating: locating,
            searching: ctrl.searching,
            favorites: favs.items,
            isFavorite: favs.isFavorite,
            onToggleFavorite: favs.toggle,
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                Selector<PlannerViewModel, bool>(
                  selector: (_, v) => v.locating,
                  builder: (_, locating, __) => field(
                    ctrl: vm.originSearch,
                    hint: S.of(context).origin,
                    color: _originColor,
                    isOrigin: true,
                    onClear: vm.clearOrigin,
                    onMyLocation: vm.useMyLocation,
                    locating: locating,
                  ),
                ),
                const SizedBox(height: 6),
                field(
                    ctrl: vm.destSearch,
                    hint: S.of(context).destination,
                    color: _destColor,
                    isOrigin: false,
                    onClear: vm.clearDest),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 26),
            child: SwapButton(
                onPressed: vm.swap, top: _originColor, bottom: _destColor),
          ),
        ],
      ),
    );
  }

  static String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Widget _buildOptionsRow(PlannerViewModel vm) {
    return Selector<PlannerViewModel, (bool, DateTime, bool)>(
      selector: (_, v) => (v.followNow, v.selectedDateTime, v.prefs.arriveBy),
      builder: (context, o, __) {
        final (followNow, selected, arriveBy) = o;
        final dt = followNow ? context.watch<ClockService>().now : selected;
        final s = S.of(context);
        final mode = arriveBy ? s.arrival : s.departure;
        final today = DateUtils.isSameDay(dt, DateTime.now());
        final when = followNow
            ? s.nowAt(_hhmm(dt))
            : '$mode ${today ? '' : '${dt.day}/${dt.month} '}${_hhmm(dt)}';
        return _optionsRow(vm, when, followNow);
      },
    );
  }

  Widget _optionsRow(PlannerViewModel vm, String when, bool followNow) {
    final btnStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      foregroundColor: _textStrong,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 2),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: OutlinedButton.icon(
              style: btnStyle,
              onPressed: () => _pickDateTime(vm),
              icon: const Icon(Icons.schedule, size: 22),
              label: Text(when, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          if (!followNow) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: vm.resetToNow,
              icon: const Icon(Icons.update),
              tooltip: S.of(context).backToNow,
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              style: btnStyle,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => PreferencesBottomSheet(
                    prefs: vm.prefs, onSave: vm.updatePrefs),
              ),
              icon: const Icon(Icons.tune, size: 22),
              label: Text(S.of(context).options,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }

  /// Puxador: tocar alterna; arrastar para baixo minimiza, para cima expande.
  Widget _buildHandle(PlannerViewModel vm) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setCollapsed(vm, !_collapsed),
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 100) _setCollapsed(vm, true);
        if (v < -100) _setCollapsed(vm, false);
      },
      child: SizedBox(
        width: double.infinity,
        height: 22,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: _scheme.outline,
                    borderRadius: BorderRadius.circular(2))),
            Icon(
                _collapsed
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 18,
                color: _scheme.outline),
          ],
        ),
      ),
    );
  }

  /// Linha única mostrada com o painel minimizado: percurso e, se houver rota,
  /// quanto falta para partir o 1.º veículo (não o início a pé).
  Widget _buildCollapsedSummary(PlannerViewModel vm) {
    return Selector<PlannerViewModel, Trip?>(
      selector: (_, v) => v.activeTrip,
      builder: (context, trip, __) {
        final now = context
            .watch<ClockService>()
            .now; // contagem atualizada a cada minuto
        return CollapsedSummary(
          trip: trip,
          from: vm.originSearch.text.text.isEmpty
              ? S.of(context).origin
              : vm.originSearch.text.text,
          to: vm.destSearch.text.text.isEmpty
              ? S.of(context).destination
              : vm.destSearch.text.text,
          now: now,
          queryDate: vm.queryDateTime,
          onExpand: () => _setCollapsed(vm, false),
          onToggleReminder: (t) => _toggleReminder(vm, t),
        );
      },
    );
  }

  /// Sininho: liga/desliga o alarme 5 min antes da partida do 1.º veículo.
  Future<void> _toggleReminder(PlannerViewModel vm, Trip trip) async {
    if (!vm.hasEndpoints) return;
    final res = await context.read<ReminderController>().toggle(
        trip,
        TripQuery(
            origin: vm.origin!,
            destination: vm.destination!,
            dateTime: vm.queryDateTime,
            prefs: vm.prefs));
    if (!mounted) return;
    final s = S.of(context);
    final msg = switch (res) {
      ReminderToggle.started => s.reminderStarted,
      ReminderToggle.stopped => s.reminderStopped,
      ReminderToggle.denied => s.reminderDenied,
      ReminderToggle.unavailable => s.reminderUnavailable,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Cabeçalho fixo do detalhe: botão bem visível para voltar + resumo da rota.
  Widget _buildDetailHeader(PlannerViewModel vm, Trip trip) {
    final subs = trip.subTrips;
    final dep = trip.departureTimeToShow ??
        subs.firstOrNull?.departureTimeToShow ??
        '--:--';
    final arr =
        trip.arrivalTimeToShow ?? subs.lastOrNull?.arrivalTimeToShow ?? '--:--';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 16, 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: _scheme.outlineVariant))),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            onPressed: vm.backToList,
            icon: const Icon(Icons.arrow_back),
            label: Text(S.of(context).backToRoutes),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          _sharing
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              : IconButton.filledTonal(
                  onPressed: () => _showShareOptions(vm),
                  icon: const Icon(Icons.share),
                  tooltip: S.of(context).share,
                ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$dep → $arr',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _textStrong)),
              if (trip.totalTripDuration != null)
                Text(trip.totalTripDuration!,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _scheme.primary)),
            ],
          ),
        ],
      ),
    );
  }

  /// Abre o Google Maps em navegação a pé entre [from] e [to].
  Widget _buildResults(PlannerViewModel vm) {
    return Selector<PlannerViewModel, (List<Trip>, int, bool, String?, bool)>(
      selector: (_, v) => (
        v.trips,
        v.selectedTripIndex,
        v.loading,
        v.errorMessage,
        v.hasEndpoints
      ),
      builder: (_, r, __) => _results(vm, r.$1, r.$2, r.$3, r.$4, r.$5),
    );
  }

  Widget _results(PlannerViewModel vm, List<Trip> trips, int selected,
      bool loading, String? error, bool canRefresh) {
    if (loading && trips.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (trips.isEmpty) {
      final String msg;
      if (error != null) {
        msg = error;
      } else if (canRefresh) {
        msg = S.of(context).noRoutesRetry;
      } else {
        msg = S.of(context).searchHint;
      }
      final text = Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Text(msg,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: _textMuted)),
      );
      if (!canRefresh) return text;
      return SizedBox(
        height: 96,
        child: RefreshIndicator(
          onRefresh: vm.refresh,
          child: ListView(
              physics: const AlwaysScrollableScrollPhysics(), children: [text]),
        ),
      );
    }

    final visible = trips.length < _visibleTrips ? trips.length : _visibleTrips;
    return SizedBox(
      height: _tripItemExtent * visible + 8,
      // Arrastar a lista para baixo (no topo) repete a pesquisa.
      child: RefreshIndicator(
        onRefresh: vm.refresh,
        child: Scrollbar(
          controller: _tripsScroll,
          thumbVisibility: trips.length > _visibleTrips,
          child: ListView.builder(
            controller: _tripsScroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
            itemExtent: _tripItemExtent,
            itemCount: trips.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TripCard(
                  trip: trips[i],
                  selected: i == selected,
                  onTap: () => vm.selectTrip(i)),
            ),
          ),
        ),
      ),
    );
  }
}
