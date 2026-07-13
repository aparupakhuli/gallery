import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/album.dart';
import '../models/media_item.dart';

class AlbumProvider extends ChangeNotifier {
  List<Album> _albums = [];
  bool _isLoading = false;

  List<Album> get albums => _albums;
  bool get isLoading => _isLoading;

  Future<void> loadAlbums() async {
    _isLoading = true;
    notifyListeners();

    try {
      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      if (!ps.isAuth) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
        type: RequestType.common,
      );

      final List<Album> albums = [];
      for (final path in paths) {
        final assets = await path.getAssetListPaged(page: 0, size: 200);
        final items = assets.map((a) => MediaItem.fromAsset(a)).toList();
        if (items.isNotEmpty) {
          albums.add(Album.fromPath(path, items));
        }
      }

      // Sort: "Recent" first, then by count descending
      albums.sort((a, b) {
        if (a.name == 'Recent' || a.name == 'All') return -1;
        if (b.name == 'Recent' || b.name == 'All') return 1;
        return b.count.compareTo(a.count);
      });

      _albums = albums;
    } catch (e) {
      debugPrint('Album load error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Virtual smart albums
  List<Album> getSmartAlbums(List<MediaItem> allMedia) {
    final List<Album> smart = [];

    // Videos
    final videos = allMedia.where((m) => m.isVideo).toList();
    if (videos.isNotEmpty) {
      smart.add(Album.virtual(
        id: 'virtual_videos',
        name: 'Videos',
        items: videos,
      ));
    }

    // Favorites
    final favorites = allMedia.where((m) => m.asset.isFavorite).toList();
    if (favorites.isNotEmpty) {
      smart.add(Album.virtual(
        id: 'virtual_favorites',
        name: 'Favorites',
        items: favorites,
      ));
    }

    // Screenshots
    final screenshots = allMedia.where((m) {
      final title = m.asset.title?.toLowerCase() ?? '';
      return title.contains('screenshot');
    }).toList();
    if (screenshots.isNotEmpty) {
      smart.add(Album.virtual(
        id: 'virtual_screenshots',
        name: 'Screenshots',
        items: screenshots,
      ));
    }

    return smart;
  }
}
