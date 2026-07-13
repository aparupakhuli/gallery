import 'package:photo_manager/photo_manager.dart';
import 'media_item.dart';

class Album {
  final String id;
  final String name;
  final AssetPathEntity? path;
  final List<MediaItem> items;
  final MediaItem? coverItem;
  final bool isVirtual; // synthetic albums like Favorites, Videos, etc.

  const Album({
    required this.id,
    required this.name,
    this.path,
    required this.items,
    this.coverItem,
    this.isVirtual = false,
  });

  int get count => items.length;
  bool get isEmpty => items.isEmpty;

  factory Album.fromPath(AssetPathEntity path, List<MediaItem> items) {
    return Album(
      id: path.id,
      name: path.name,
      path: path,
      items: items,
      coverItem: items.isNotEmpty ? items.first : null,
    );
  }

  factory Album.virtual({
    required String id,
    required String name,
    required List<MediaItem> items,
  }) {
    return Album(
      id: id,
      name: name,
      items: items,
      coverItem: items.isNotEmpty ? items.first : null,
      isVirtual: true,
    );
  }
}
