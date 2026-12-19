import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/place.dart';
import '../services/favorites_service.dart';
import 'search_field.dart' show PlaceLogo;
import '../l10n/strings.dart';

/// Gestão de favoritos: arrastar para reordenar, remover com o caixote e
/// mudar o nome dos pontos no mapa com o lápis.
Future<void> showFavoritesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _FavoritesSheet(),
  );
}

class _FavoritesSheet extends StatelessWidget {
  const _FavoritesSheet();

  Future<void> _rename(
      BuildContext context, FavoritesService favs, Place p) async {
    final name =
        await showPlaceNameDialog(context, p, title: S.of(context).rename);
    if (name != null) await favs.rename(p, name);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final favs = context.watch<FavoritesService>();
    final items = favs.items;
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(S.of(context).favorites,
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
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Text(
                  S.of(context).noFavoritesLong,
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Text(S.of(context).dragToReorder,
                    style: TextStyle(
                        fontSize: 13, color: scheme.onSurfaceVariant)),
              ),
              Flexible(
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: items.length,
                  onReorderItem: favs.reorder,
                  itemBuilder: (context, i) {
                    final p = items[i];
                    final sub = [
                      if (p.customName != null) p.name,
                      if (p.isHub)
                        S.of(context).stopsCount(p.hubCount)
                      else if (p.isStop)
                        S.of(context).stop,
                      p.operator ?? ''
                    ].where((e) => e.isNotEmpty).join(' · ');
                    return ListTile(
                      key: ValueKey(p.key),
                      leading: PlaceLogo(place: p),
                      title: Text(p.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface)),
                      subtitle: sub.isEmpty
                          ? null
                          : Text(sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurfaceVariant)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (p.canRename)
                            IconButton(
                              icon: Icon(Icons.edit_outlined,
                                  color: scheme.onSurfaceVariant),
                              tooltip: S.of(context).rename,
                              onPressed: () => _rename(context, favs, p),
                            ),
                          IconButton(
                            icon:
                                Icon(Icons.delete_outline, color: scheme.error),
                            tooltip: S.of(context).remove,
                            onPressed: () => favs.remove(p),
                          ),
                          ReorderableDragStartListener(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(Icons.drag_handle,
                                  color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Pede um nome para [place]; null se for cancelado.
Future<String?> showPlaceNameDialog(BuildContext context, Place place,
        {required String title, bool empty = false}) =>
    showDialog<String>(
        context: context,
        builder: (_) => _RenameDialog(
            place: place,
            title: title,
            initial: empty ? '' : place.displayName));

class _RenameDialog extends StatefulWidget {
  final Place place;
  final String title;
  final String initial;
  const _RenameDialog(
      {required this.place, required this.title, required this.initial});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initial)
        ..selection =
            TextSelection(baseOffset: 0, extentOffset: widget.initial.length);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        // Sem texto, fica o nome original (mostrado como sugestão).
        decoration: InputDecoration(hintText: widget.place.name),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        FilledButton(onPressed: _save, child: Text(s.save)),
      ],
    );
  }
}
