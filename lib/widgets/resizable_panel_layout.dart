import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n/strings.dart';

/// Alturas do painel: minimizado, por omissão e (só no detalhe) 2/3 do ecrã.
enum PanelSize { collapsed, normal, expanded }

/// Mapa em cima e painel em baixo, redimensionado só por arrastamento.
///
/// O painel segue o dedo e, ao largar, encaixa na altura mais próxima (ou na
/// seguinte, se for um gesto rápido). Pode arrastar-se por qualquer zona do
/// painel que não tenha scroll próprio e por uma faixa junto à borda do mapa,
/// para que falhar a pega por pouco não conte como toque no mapa.
class ResizablePanelLayout extends StatefulWidget {
  final Widget map;

  /// Conteúdo normal; no detalhe ocupa toda a altura disponível.
  final Widget content;

  /// Resumo mostrado com o painel minimizado.
  final Widget collapsedContent;

  /// Detalhe de uma rota: meio ecrã por omissão e 2/3 quando expandido.
  final bool detail;

  /// Chamado no fim da animação, quando o painel muda de altura.
  final VoidCallback onResized;

  const ResizablePanelLayout({
    super.key,
    required this.map,
    required this.content,
    required this.collapsedContent,
    required this.detail,
    required this.onResized,
  });

  static const double listMax = 0.7;
  static const double detailNormal = 0.5;
  static const double detailExpanded = 2 / 3;

  static const double handleHeight = 28;

  /// Faixa sobre a borda do mapa que também arrasta (e não passa toques).
  static const double grabStrip = 18;

  @override
  State<ResizablePanelLayout> createState() => _ResizablePanelLayoutState();
}

class _ResizablePanelLayoutState extends State<ResizablePanelLayout> {
  static const _animation = Duration(milliseconds: 250);
  static const double _flingVelocity = 300;

  /// Sem gesto rápido, distância mínima para mudar de altura na listagem.
  static const double _minDrag = 48;

  final GlobalKey _panelKey = GlobalKey();
  Timer? _resized;

  PanelSize _size = PanelSize.normal;

  /// Altura durante o arrastamento (null: em repouso).
  double? _dragHeight;
  double _dragStart = 0;

  double get _panelHeight => _panelKey.currentContext?.size?.height ?? 0;

  @override
  void didUpdateWidget(ResizablePanelLayout old) {
    super.didUpdateWidget(old);
    // Os 2/3 são só do detalhe: ao sair, volta à altura por omissão.
    if (!widget.detail && _size == PanelSize.expanded) _size = PanelSize.normal;
  }

  @override
  void dispose() {
    _resized?.cancel();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    FocusScope.of(context).unfocus();
    _dragStart = _panelHeight;
    setState(() => _dragHeight = _dragStart);
  }

  void _update(DragUpdateDetails d, double screen, double bottom) {
    var h = _dragHeight;
    if (h == null) return;
    // O conteúdo pode ser mais baixo do que o limite: descer logo a partir dele.
    if (d.delta.dy > 0) h = math.min(h, _panelHeight);
    final max = screen *
        (widget.detail
            ? ResizablePanelLayout.detailExpanded
            : ResizablePanelLayout.listMax);
    final min = math.min(ResizablePanelLayout.handleHeight + 32 + bottom, max);
    setState(() => _dragHeight = (h! - d.delta.dy).clamp(min, max).toDouble());
  }

  void _end(double velocity, double screen) {
    final h = _dragHeight;
    if (h == null) return;
    final before = _size;
    setState(() {
      _size = _snap(
          widget.detail ? h : math.min(h, _panelHeight), velocity, screen);
      _dragHeight = null;
    });
    // O mapa muda de tamanho com o painel: avisar no fim da animação.
    if (_size != before) _notifyResized();
  }

  void _notifyResized() {
    _resized?.cancel();
    _resized = Timer(_animation + const Duration(milliseconds: 30), () {
      if (mounted) widget.onResized();
    });
  }

  /// Altura onde o painel encaixa ao largar; [velocity] positiva é para baixo.
  PanelSize _snap(double height, double velocity, double screen) {
    final up = velocity < -_flingVelocity, down = velocity > _flingVelocity;
    if (!widget.detail) {
      if (up) return PanelSize.normal;
      if (down) return PanelSize.collapsed;
      final moved = height - _dragStart;
      if (moved > _minDrag) return PanelSize.normal;
      if (moved < -_minDrag) return PanelSize.collapsed;
      return _size;
    }
    const normal = ResizablePanelLayout.detailNormal;
    const expanded = ResizablePanelLayout.detailExpanded;
    final f = height / screen;
    if (up) return f < normal ? PanelSize.normal : PanelSize.expanded;
    if (down) return f > normal ? PanelSize.normal : PanelSize.collapsed;
    if (f < normal / 2) return PanelSize.collapsed;
    return f < (normal + expanded) / 2 ? PanelSize.normal : PanelSize.expanded;
  }

  /// Para leitores de ecrã, que não arrastam: uma altura acima ou abaixo.
  void _step(int by) {
    final last = widget.detail ? PanelSize.expanded : PanelSize.normal;
    final next = (_size.index + by).clamp(0, last.index);
    if (next == _size.index) return;
    setState(() => _size = PanelSize.values[next]);
    _notifyResized();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.maxHeight;
        final drag = _dragHeight;
        final collapsed = drag == null
            ? _size == PanelSize.collapsed
            : drag < ResizablePanelLayout.handleHeight + 100 + bottom;
        final maxHeight = drag ??
            screen *
                (!widget.detail || collapsed
                    ? ResizablePanelLayout.listMax
                    : _size == PanelSize.expanded
                        ? ResizablePanelLayout.detailExpanded
                        : ResizablePanelLayout.detailNormal);

        Widget draggable(Widget? child) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onVerticalDragStart: _start,
              onVerticalDragUpdate: (d) => _update(d, screen, bottom),
              onVerticalDragEnd: (d) => _end(d.primaryVelocity ?? 0, screen),
              onVerticalDragCancel: () => _end(0, screen),
              child: child,
            );

        return Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: widget.map),
                  Positioned(
                    left: 0,
                    right: 60, // deixa livre o botão de atribuição do mapa
                    bottom: 0,
                    height: ResizablePanelLayout.grabStrip,
                    child: draggable(null),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Container(
                key: _panelKey,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: const [
                    BoxShadow(blurRadius: 12, color: Colors.black26)
                  ],
                ),
                child: draggable(
                  SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: S.of(context).panelHeight,
                          onIncrease: () => _step(1),
                          onDecrease: () => _step(-1),
                          child: const _Handle(),
                        ),
                        Flexible(
                          child: AnimatedSize(
                            // Ao arrastar, segue o dedo sem atraso.
                            duration: drag == null
                                ? _animation
                                : const Duration(milliseconds: 1),
                            curve: Curves.easeOut,
                            alignment: Alignment.topCenter,
                            child: collapsed
                                ? SingleChildScrollView(
                                    child: widget.collapsedContent)
                                : widget.content,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Barra que indica que o painel se arrasta; não reage a toques.
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: ResizablePanelLayout.handleHeight,
      child: Center(
        child: Container(
          width: 48,
          height: 5,
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: BorderRadius.circular(3)),
        ),
      ),
    );
  }
}
