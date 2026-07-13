import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/media_item.dart';

enum GalleryLoadState { idle, loading, loaded, error, denied }

enum GridViewType { small, medium, large, day }

class GalleryProvider extends ChangeNotifier {
  GalleryLoadState _state = GalleryLoadState.idle;
  List<MediaItem> _allMedia = [];
  List<MediaItem> _filteredMedia = [];
  List<MediaItem> _selectedItems = [];
  bool _isSelectionMode = false;
  GridViewType _gridViewType = GridViewType.medium;
  String _searchQuery = '';
  MediaFilter _activeFilter = MediaFilter.all;

  // Getters
  GalleryLoadState get state => _state;
  List<MediaItem> get allMedia => _filteredMedia;
  List<MediaItem> get selectedItems => _selectedItems;
  bool get isSelectionMode => _isSelectionMode;
  GridViewType get gridViewType => _gridViewType;
  String get searchQuery => _searchQuery;
  MediaFilter get activeFilter => _activeFilter;
  int get selectedCount => _selectedItems.length;
  bool get hasSelection => _selectedItems.isNotEmpty;

  int get crossAxisCount {
    switch (_gridViewType) {
      case GridViewType.small:
        return 5;
      case GridViewType.medium:
        return 3;
      case GridViewType.large:
        return 2;
      case GridViewType.day:
        return 4;
    }
  }

  Future<void> loadMedia() async {
    _state = GalleryLoadState.loading;
    notifyListeners();

    try {
      final PermissionState ps = await PhotoManager.requestPermissionExtend();

      debugPrint("========================================");
      debugPrint("Gallery Loading Started");
      debugPrint("Permission Granted: ${ps.isAuth}");

      if (!ps.isAuth) {
        debugPrint("Gallery permission denied.");

        _state = GalleryLoadState.denied;
        notifyListeners();
        return;
      }

      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        onlyAll: true,
        type: RequestType.common,
      );

      debugPrint("Albums Found: ${albums.length}");

      if (albums.isEmpty) {
        debugPrint("No albums found.");

        _allMedia = [];
        _filteredMedia = [];

        _state = GalleryLoadState.loaded;
        notifyListeners();
        return;
      }

      final AssetPathEntity allAlbum = albums.first;

      debugPrint("Album Name: ${allAlbum.name}");

      final int count = await allAlbum.assetCountAsync;

      debugPrint("Total Assets: $count");

      if (count == 0) {
        _allMedia = [];
        _filteredMedia = [];

        _state = GalleryLoadState.loaded;
        notifyListeners();
        return;
      }

      final List<AssetEntity> assets = await allAlbum.getAssetListRange(
        start: 0,
        end: count,
      );

      debugPrint("Assets Loaded: ${assets.length}");

      final List<MediaItem> items = [];

      for (final asset in assets) {
        try {
          items.add(MediaItem.fromAsset(asset));
        } catch (e) {
          debugPrint("Error creating MediaItem: $e");
        }
      }

      debugPrint("MediaItems Created: ${items.length}");

      items.sort(
        (a, b) => b.createDateTime.compareTo(a.createDateTime),
      );

      _allMedia = items;

      _applyFilter();

      debugPrint("Filtered Media: ${_filteredMedia.length}");

      _state = GalleryLoadState.loaded;

      debugPrint("Gallery Loaded Successfully");
      debugPrint("========================================");
    } catch (e, stackTrace) {
      debugPrint("Gallery Error: $e");
      debugPrint(stackTrace.toString());

      _state = GalleryLoadState.error;
    }

    notifyListeners();
  }

  void setFilter(MediaFilter filter) {
    _activeFilter = filter;
    _applyFilter();
    notifyListeners();
  }

  void setGridViewType(GridViewType type) {
    _gridViewType = type;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    List<MediaItem> result = List.from(_allMedia);

    switch (_activeFilter) {
      case MediaFilter.all:
        break;
      case MediaFilter.photos:
        result = result.where((m) => m.isImage).toList();
        break;
      case MediaFilter.videos:
        result = result.where((m) => m.isVideo).toList();
        break;
      case MediaFilter.favorites:
        result = result.where((m) => m.asset.isFavorite).toList();
        break;
    }

    _filteredMedia = result;
  }

  // ================= Selection =================

  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;

    if (!_isSelectionMode) {
      _selectedItems.clear();
    }

    notifyListeners();
  }

  void enterSelectionMode(MediaItem item) {
    _isSelectionMode = true;
    _selectedItems = [item];
    notifyListeners();
  }

  void toggleItemSelection(MediaItem item) {
    if (_selectedItems.contains(item)) {
      _selectedItems.remove(item);

      if (_selectedItems.isEmpty) {
        _isSelectionMode = false;
      }
    } else {
      _selectedItems.add(item);
    }

    notifyListeners();
  }

  bool isSelected(MediaItem item) => _selectedItems.contains(item);

  void selectAll() {
    _selectedItems = List.from(_filteredMedia);
    notifyListeners();
  }

  void clearSelection() {
    _selectedItems.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  Future<void> deleteSelected() async {
    try {
      final ids = _selectedItems.map((m) => m.id).toList();

      await PhotoManager.editor.deleteWithIds(ids);

      _allMedia.removeWhere((m) => ids.contains(m.id));

      _applyFilter();

      clearSelection();
    } catch (e) {
      debugPrint('Delete error: $e');
    }
  }

  // ================= NEW METHOD =================

  Future<void> deleteItems(List<String> ids) async {
    try {
      await PhotoManager.editor.deleteWithIds(ids);

      _allMedia.removeWhere((item) => ids.contains(item.id));

      _filteredMedia.removeWhere((item) => ids.contains(item.id));

      _selectedItems.removeWhere((item) => ids.contains(item.id));

      _applyFilter();

      notifyListeners();
    } catch (e) {
      debugPrint('Delete error: $e');
    }
  }

  // ================= Timeline =================

  Map<String, List<MediaItem>> get mediaByDate {
    final Map<String, List<MediaItem>> grouped = {};

    for (final item in _filteredMedia) {
      final key = _formatDateKey(item.createDateTime);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return grouped;
  }

  String _formatDateKey(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }

    final yesterday = now.subtract(const Duration(days: 1));

    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

enum MediaFilter {
  all,
  photos,
  videos,
  favorites,
}
