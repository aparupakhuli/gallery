import 'package:photo_manager/photo_manager.dart';

enum MediaType { image, video, gif }

class MediaItem {
  final String id;
  final AssetEntity asset;
  final MediaType type;
  final DateTime createDateTime;
  final int? width;
  final int? height;
  final int? duration; // in seconds, for videos
  final String? mimeType;

  const MediaItem({
    required this.id,
    required this.asset,
    required this.type,
    required this.createDateTime,
    this.width,
    this.height,
    this.duration,
    this.mimeType,
  });

  factory MediaItem.fromAsset(AssetEntity asset) {
    MediaType type;
    if (asset.type == AssetType.video) {
      type = MediaType.video;
    } else if (asset.mimeType?.contains('gif') == true) {
      type = MediaType.gif;
    } else {
      type = MediaType.image;
    }

    return MediaItem(
      id: asset.id,
      asset: asset,
      type: type,
      createDateTime: asset.createDateTime,
      width: asset.width,
      height: asset.height,
      duration: asset.duration,
      mimeType: asset.mimeType,
    );
  }

  bool get isVideo => type == MediaType.video;
  bool get isImage => type == MediaType.image || type == MediaType.gif;

  String get durationString {
    if (duration == null) return '';
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get aspectRatio {
    if (width == null || height == null || height == 0) return 1.0;
    return width! / height!;
  }
}
