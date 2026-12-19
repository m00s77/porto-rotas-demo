part of 'planner_screen.dart';

/// Partilha da rota (texto e imagem do mapa) e navegação a pé no Google Maps.
mixin _PlannerShare on State<PlannerScreen> {
  /// Para captar uma imagem do mapa (partilha da rota completa).
  final GlobalKey _mapKey = GlobalKey();
  bool _sharing = false;

  Future<void> _openWalkNavigation(LatLng from, LatLng to) async {
    String ll(LatLng p) =>
        '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=${ll(from)}&destination=${ll(to)}'
      '&travelmode=walking&dir_action=navigate',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.of(context).cantOpenMaps)));
    }
  }

  TripShare? _tripShare(PlannerViewModel vm) {
    final trip = vm.activeTrip;
    if (trip == null || vm.origin == null || vm.destination == null) {
      return null;
    }
    String name(String t, String fallback) =>
        t.trim().isEmpty ? fallback : t.trim();
    return TripShare(
      trip: trip,
      originName: name(vm.originSearch.text.text, S.of(context).origin),
      destName: name(vm.destSearch.text.text, S.of(context).destination),
      origin: vm.origin!,
      destination: vm.destination!,
      date: vm.queryDateTime,
    );
  }

  /// Escolha do que partilhar; o envio usa a folha de partilha do sistema
  /// (WhatsApp, Messenger, Instagram, email, mensagens, outras apps instaladas).
  Future<void> _showShareOptions(PlannerViewModel vm) async {
    final share = _tripShare(vm);
    if (share == null) return;
    final choice = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        Widget option(
                int value, IconData icon, String title, String subtitle) =>
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              title: Text(title,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface)),
              subtitle: Text(subtitle,
                  style:
                      TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
              onTap: () => Navigator.pop(ctx, value),
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
                child: Row(
                  children: [
                    Icon(Icons.share, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(S.of(context).share,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: scheme.onSurface)),
                    ),
                    IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: S.of(context).close,
                        onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),
              const Divider(height: 1),
              option(1, Icons.flag, S.of(context).shareOptDest,
                  S.of(context).shareOptDestDesc),
              option(2, Icons.alt_route, S.of(context).shareOptFull,
                  S.of(context).shareOptFullDesc),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
    if (choice == null || !mounted) return;

    // O iPad (e o iOS 26) mostra a partilha num balão: precisa de uma origem.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : Rect.fromCenter(
            center: box.localToGlobal(box.size.center(Offset.zero)),
            width: 1,
            height: 1);

    setState(() => _sharing = true);
    try {
      if (choice == 1) {
        await SharePlus.instance.share(ShareParams(
          text: share.destinationText(),
          subject: S.current.shareSubjectArrival(share.destName),
          sharePositionOrigin: origin,
        ));
      } else {
        final image = await _captureMap(vm);
        await SharePlus.instance.share(ShareParams(
          text: share.fullRouteText(),
          subject:
              S.current.shareSubjectRoute(share.originName, share.destName),
          sharePositionOrigin: origin,
          files: image == null
              ? null
              : [
                  XFile.fromData(image, mimeType: 'image/png', name: 'rota.png')
                ],
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.current.shareFailed(e))));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  /// Imagem PNG do mapa com a rota enquadrada (null se falhar).
  Future<Uint8List?> _captureMap(PlannerViewModel vm) async {
    try {
      vm.fitRoute();
      // Dar tempo para os tiles do novo enquadramento carregarem.
      await Future.delayed(const Duration(milliseconds: 900));
      final boundary =
          _mapKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final img = await boundary.toImage(pixelRatio: 2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (e) {
      debugPrint('captureMap: $e');
      return null;
    }
  }
}
