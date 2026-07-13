<<<<<<< HEAD
# Gallery — Flutter

A pixel-faithful clone of UI Gallery app built with Flutter. Works on Android & iOS.

## Features

| Feature | Status |
|---------|--------|
| Photo timeline (grouped by date) | ✅ |
| Video playback with Chewie player | ✅ |
| Album view (All, Smart, Custom) | ✅ |
| Explore / Memories / Highlights | ✅ |
| Multi-select with batch delete/share | ✅ |
| Filter: All / Photos / Videos | ✅ |
| Zoom & swipe photo viewer | ✅ |
| Grid density toggle (2/3/4/5 cols) | ✅ |
| Dark mode support | ✅ |
| Search by filename | ✅ |
| Photo info (date, size, type) | ✅ |
| Share photos & videos | ✅ |
| UI Orange theme (#FF6900) | ✅ |

## Setup

### Requirements
- Flutter 3.10+
- Dart 3.0+
- Android SDK 21+ / iOS 12+

### 1. Install Flutter
```bash
# Download Flutter SDK from https://flutter.dev/docs/get-started/install
flutter doctor   # verify installation
```

### 2. Get dependencies
```bash
cd gallery
flutter pub get
```

### 3. Run on Android
```bash
flutter run
```
Or build APK:
```bash
flutter build apk --release
# APK saved to: build/app/outputs/flutter-apk/app-release.apk
```

### 4. Run on iOS
```bash
cd ios && pod install && cd ..
flutter run
```

## Permissions

**Android** (already in `AndroidManifest.xml`):
- `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` (Android 13+)
- `READ_EXTERNAL_STORAGE` (Android ≤12)

**iOS** (already in `Info.plist`):
- `NSPhotoLibraryUsageDescription`

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── theme/
│   └──theme.dart          # UI theme, colors, typography
├── models/
│   ├── media_item.dart        # Photo/video model
│   └── album.dart             # Album model
├── providers/
│   ├── gallery_provider.dart  # Media loading, selection, filter
│   ├── album_provider.dart    # Album management
│   └── settings_provider.dart # App settings/preferences
├── screens/
│   ├── main_screen.dart       # Bottom nav container
│   ├── photos_screen.dart     # Timeline (Tab 1)
│   ├── albums_screen.dart     # Albums grid (Tab 2)
│   ├── explore_screen.dart    # Memories/Explore (Tab 3)
│   ├── photo_viewer_screen.dart # Fullscreen viewer + swipe
│   ├── album_detail_screen.dart # Album contents
│   └── video_player_screen.dart # Video playback
└── widgets/
    ├── media_thumbnail.dart   # Grid thumbnail with badges
    ├── album_thumbnail.dart   # Album card
    ├── selection_app_bar.dart # Multi-select toolbar
    ├── permission_denied_view.dart
    └── empty_gallery_view.dart
```

## Key Libraries
- `photo_manager` — device media access
- `photo_view` + `photo_view_gallery` — pinch-zoom viewer
- `chewie` + `video_player` — video playback
- `provider` — state management
- `share_plus` — sharing files
- `permission_handler` — runtime permissions
=======
# Gallary
A high-performance Flutter Gallery app showcasing clean architecture, state management with Provider, optimized media loading, album organization, favorites, secure private folders, and an intuitive Material Design UI.
>>>>>>> 5d60c5d7e76794f46a1e1229dc16f9f1d52778b6
