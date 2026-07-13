import 'package:flutter/material.dart';
import '../database/favorite_database.dart';
class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => _favoriteIds;

  Future<void> loadFavorites() async {
    final ids = await FavoriteDatabase.instance.getFavorites();

    _favoriteIds
      ..clear()
      ..addAll(ids);

    notifyListeners();
  }

  bool isFavorite(String id) {
    return _favoriteIds.contains(id);
  }

  Future<void> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      await FavoriteDatabase.instance.removeFavorite(id);
      _favoriteIds.remove(id);
    } else {
      await FavoriteDatabase.instance.addFavorite(id);
      _favoriteIds.add(id);
    }

    notifyListeners();
  }
}