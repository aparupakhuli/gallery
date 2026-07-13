import 'package:flutter/material.dart';
import '../models/media_item.dart';

class PrivateFolderProvider extends ChangeNotifier {
  final List<MediaItem> _privateItems = [];

  List<MediaItem> get privateItems => List.unmodifiable(_privateItems);

  bool get hasPrivateItems => _privateItems.isNotEmpty;

  void addToPrivate(MediaItem item) {
    if (!_privateItems.any((e) => e.id == item.id)) {
      _privateItems.add(item);
      notifyListeners();
    }
  }

  void addMultipleToPrivate(List<MediaItem> items) {
    bool changed = false;

    for (final item in items) {
      if (!_privateItems.any((e) => e.id == item.id)) {
        _privateItems.add(item);
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  void removeFromPrivate(MediaItem item) {
    _privateItems.removeWhere((e) => e.id == item.id);
    notifyListeners();
  }

  void clearPrivateFolder() {
    _privateItems.clear();
    notifyListeners();
  }

  bool isPrivate(MediaItem item) {
    return _privateItems.any((e) => e.id == item.id);
  }
}