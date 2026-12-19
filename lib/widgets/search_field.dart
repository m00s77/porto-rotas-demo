import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../services/cached_tile_provider.dart';
import '../../models/place.dart';
import '../l10n/strings.dart';

class SearchField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final Color iconColor;
  final List<Place> suggestions;
  final ValueChanged<String> onChanged;
  final ValueChanged<Place> onSelect;
  final VoidCallback onClear;

  /// Se definido, mostra um botão "usar a minha localização" quando o campo está vazio.
  final VoidCallback? onMyLocation;
  final bool locating;

  /// Pesquisa em curso: mostra uma barra fina por baixo da caixa.
  final bool searching;

  /// Favoritos: abertos pela estrela da caixa; estrela em cada sugestão.
  final List<Place> favorites;
  final bool Function(Place) isFavorite;
  final ValueChanged<Place> onToggleFavorite;

  /// Guarda nos favoritos o ponto da caixa (tocado no mapa ou a posição atual);
  /// null se não houver nenhum.
  final VoidCallback? onSavePoint;

  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.iconColor,
    required this.suggestions,
    required this.onChanged,
    required this.onSelect,
    required this.onClear,
    required this.favorites,
    required this.isFavorite,
    required this.onToggleFavorite,
    this.onSavePoint,
    this.onMyLocation,
    this.locating = false,
    this.searching = false,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final FocusNode _focus = FocusNode();

  /// Lista de favoritos aberta pela estrela; fecha ao escolher ou ao escrever.
  bool _showFavs = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _select(Place p) {
    _focus.unfocus();
    setState(() => _showFavs = false);
    widget.onSelect(p);
  }

  void _toggleFavs() {
    if (widget.favorites.isEmpty && widget.onSavePoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.of(context).noFavoritesShort),
      ));
      return;
    }
    setState(() => _showFavs = !_showFavs);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;
        final showFavorites = _showFavs &&
            (widget.favorites.isNotEmpty || widget.onSavePoint != null);
        final starColor =
            _showFavs ? const Color(0xFFF59E0B) : scheme.onSurfaceVariant;
        final favButton = IconButton(
          icon: Icon(
              _showFavs ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 24,
              color: starColor),
          onPressed: _toggleFavs,
          tooltip: S.of(context).favorites,
          visualDensity: VisualDensity.compact,
        );
        Widget? action;
        if (widget.locating) {
          action = const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2)),
          );
        } else if (hasText) {
          action = IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: widget.onClear,
              tooltip: S.of(context).clear,
              visualDensity: VisualDensity.compact);
        } else if (widget.onMyLocation != null) {
          action = IconButton(
            icon: const Icon(Icons.my_location, size: 20),
            onPressed: widget.onMyLocation,
            tooltip: S.of(context).useMyLocation,
            visualDensity: VisualDensity.compact,
          );
        }
        return Column(
          children: [
            TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: (t) {
                if (_showFavs) setState(() => _showFavs = false);
                widget.onChanged(t);
              },
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface),
              decoration: InputDecoration(
                isDense: true,
                hintText: widget.hint,
                hintStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant),
                prefixIcon:
                    Icon(Icons.location_on, size: 26, color: widget.iconColor),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    favButton,
                    if (action != null) action,
                    const SizedBox(width: 4)
                  ],
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
            if (widget.searching)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: const LinearProgressIndicator(minHeight: 2),
                ),
              ),
            if (showFavorites)
              _SuggestionList(
                title: S.of(context).favorites,
                suggestions: widget.favorites,
                onSelect: _select,
                isFavorite: widget.isFavorite,
                onToggleFavorite: widget.onToggleFavorite,
                onSavePoint: widget.onSavePoint == null
                    ? null
                    : () {
                        _focus.unfocus();
                        setState(() => _showFavs = false);
                        widget.onSavePoint!();
                      },
              )
            else if (widget.suggestions.isNotEmpty)
              _SuggestionList(
                suggestions: widget.suggestions,
                onSelect: _select,
                isFavorite: widget.isFavorite,
                onToggleFavorite: widget.onToggleFavorite,
              ),
          ],
        );
      },
    );
  }
}

/// Lista de sugestões com 3 linhas visíveis; as restantes com scroll.
class _SuggestionList extends StatefulWidget {
  static const int visible = 3;
  static const double itemHeight = 60;
  static const double titleHeight = 30;
  static const double saveHeight = 48;

  final String? title;
  final List<Place> suggestions;
  final ValueChanged<Place> onSelect;
  final bool Function(Place) isFavorite;
  final ValueChanged<Place> onToggleFavorite;

  /// Primeira linha "Guardar este ponto".
  final VoidCallback? onSavePoint;

  const _SuggestionList({
    this.onSavePoint,
    this.title,
    required this.suggestions,
    required this.onSelect,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<_SuggestionList> createState() => _SuggestionListState();
}

class _SuggestionListState extends State<_SuggestionList> {
  // A Scrollbar sempre visível precisa de um ScrollController próprio.
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = widget.suggestions;
    final shown = items.length < _SuggestionList.visible
        ? items.length
        : _SuggestionList.visible;
    final titleH = widget.title == null ? 0.0 : _SuggestionList.titleHeight;
    final saveH = widget.onSavePoint == null ? 0.0 : _SuggestionList.saveHeight;
    // TextFieldTapRegion: tocar na lista não conta como "tocar fora" da caixa.
    return TextFieldTapRegion(
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        height:
            _SuggestionList.itemHeight * shown + titleH + saveH + 2, // contorno
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)],
        ),
        // Material próprio: fundo do tema e efeito de toque visível nos ListTile.
        child: Material(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (widget.title != null)
                SizedBox(
                  height: titleH,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 18, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 6),
                        Text(widget.title!,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
              if (widget.onSavePoint != null)
                SizedBox(
                  height: saveH,
                  child: InkWell(
                    onTap: widget.onSavePoint,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Icon(Icons.add_location_alt_outlined,
                              size: 22, color: scheme.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(S.of(context).savePoint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Scrollbar(
                  controller: _scroll,
                  thumbVisibility: items.length > _SuggestionList.visible,
                  child: ListView.builder(
                    controller: _scroll,
                    padding: EdgeInsets.zero,
                    itemExtent: _SuggestionList.itemHeight,
                    itemCount: items.length,
                    itemBuilder: (_, i) => _PlaceTile(
                      place: items[i],
                      favorite: widget.isFavorite(items[i]),
                      onTap: () => widget.onSelect(items[i]),
                      onToggleFavorite: () => widget.onToggleFavorite(items[i]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final Place place;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _PlaceTile(
      {required this.place,
      required this.favorite,
      required this.onTap,
      required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = place;
    final opText = p.hubOperators.isNotEmpty
        ? p.hubOperators.join(', ')
        : (p.operator ?? '');
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 12, right: 4),
      leading: PlaceLogo(place: p),
      title: Text(p.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface)),
      // "4 paragens · Demo Bus" (grupo) ou "Paragem · Demo Metro".
      subtitle: Text.rich(
        TextSpan(children: [
          if (p.isHub)
            TextSpan(
                text: S.of(context).stopsCount(p.hubCount),
                style: TextStyle(
                    color: scheme.primary, fontWeight: FontWeight.w700))
          else if (p.isStop)
            TextSpan(text: S.of(context).stop),
          if ((p.isHub || p.isStop) && opText.isNotEmpty)
            const TextSpan(text: '   '),
          if (opText.isNotEmpty) TextSpan(text: opText),
        ]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      ),
      trailing: IconButton(
        icon: Icon(
          favorite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: favorite ? const Color(0xFFF59E0B) : scheme.onSurfaceVariant,
        ),
        tooltip:
            favorite ? S.of(context).removeFavorite : S.of(context).addFavorite,
        onPressed: onToggleFavorite,
      ),
      onTap: onTap,
    );
  }
}

/// Logo(s) do operador; para grupos com vários operadores, até 2 sobrepostos.
/// Fundo claro fixo, porque os logos são pensados para fundo branco (também no modo escuro).
class PlaceLogo extends StatelessWidget {
  static const double size = 38;
  final Place place;
  const PlaceLogo({super.key, required this.place});

  Widget _bubble(BuildContext context, String? url) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Icon(
      place.isStop ? Icons.directions_bus : Icons.place,
      size: 20,
      color: const Color(0xFF475569),
    );
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: url == null
          ? fallback
          : Image(
              // Cache em disco + descodificação pequena (os PNG originais são grandes).
              image: ResizeImage(
                CachedNetworkImageProvider(url,
                    cacheManager: AppImageCaches.logos),
                width: 96,
              ),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logos = place.logos.take(2).toList();
    if (logos.length < 2) return _bubble(context, logos.firstOrNull);
    return SizedBox(
      width: size + 14,
      height: size,
      child: Stack(children: [
        Positioned(left: 14, child: _bubble(context, logos[1])),
        Positioned(left: 0, child: _bubble(context, logos[0])),
      ]),
    );
  }
}
