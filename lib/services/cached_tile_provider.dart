import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_map/flutter_map.dart';

/// Caches em disco: os tiles do mapa e os logos dos operadores ficam no
/// telemóvel e não voltam a ser descarregados a cada arranque.
class AppImageCaches {
  static final CacheManager tiles = CacheManager(Config(
    'map_tiles',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 4000,
  ));

  static final CacheManager logos = CacheManager(Config(
    'operator_logos',
    stalePeriod: const Duration(days: 60),
    maxNrOfCacheObjects: 300,
  ));
}

/// TileProvider do flutter_map que lê primeiro da cache em disco.
class CachedTileProvider extends TileProvider {
  CachedTileProvider({super.headers});

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      CachedNetworkImageProvider(
        getTileUrl(coordinates, options),
        cacheManager: AppImageCaches.tiles,
        headers: headers,
      );
}
