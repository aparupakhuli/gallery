import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _showVideoThumbnailDuration = true;
  bool _showDateInTimeline = true;
  bool _autoPlayVideos = false;
  int _gridColumns = 3;

  ThemeMode get themeMode => _themeMode;
  bool get showVideoThumbnailDuration => _showVideoThumbnailDuration;
  bool get showDateInTimeline => _showDateInTimeline;
  bool get autoPlayVideos => _autoPlayVideos;
  int get gridColumns => _gridColumns;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    _showVideoThumbnailDuration =
        prefs.getBool('showVideoDuration') ?? true;
    _showDateInTimeline = prefs.getBool('showDateInTimeline') ?? true;
    _autoPlayVideos = prefs.getBool('autoPlayVideos') ?? false;
    _gridColumns = prefs.getInt('gridColumns') ?? 3;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  Future<void> setGridColumns(int columns) async {
    _gridColumns = columns;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('gridColumns', columns);
    notifyListeners();
  }

  Future<void> toggleAutoPlay() async {
    _autoPlayVideos = !_autoPlayVideos;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoPlayVideos', _autoPlayVideos);
    notifyListeners();
  }

  Future<void> toggleShowDates() async {
    _showDateInTimeline = !_showDateInTimeline;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showDateInTimeline', _showDateInTimeline);
    notifyListeners();
  }
}
