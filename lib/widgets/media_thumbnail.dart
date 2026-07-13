import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/media_item.dart';
import '../theme/theme.dart';

class MediaThumbnail extends StatefulWidget {
  final MediaItem item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const MediaThumbnail({
    super.key,
    required this.item,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onTap,
    this.onLongPress,
  });

  @override
  State<MediaThumbnail> createState() => _MediaThumbnailState();
}

// Simple in-memory cache so scrolling a tile off-screen and back doesn't
// re-decode the thumbnail from disk every time. Keyed by asset id + size.
class _ThumbnailCache {
  static final Map<String, Uint8List> _cache = {};

  static Uint8List? get(String key) => _cache[key];

  static void put(String key, Uint8List data) {
    // Keep the cache from growing without bound.
    if (_cache.length > 500) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = data;
  }
}

class _MediaThumbnailState extends State<MediaThumbnail> {
  Uint8List? _thumb;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    final cacheKey = '${widget.item.id}_300';
    final cached = _ThumbnailCache.get(cacheKey);
    if (cached != null) {
      setState(() {
        _thumb = cached;
        _loading = false;
      });
      return;
    }

    try {
      final data = await widget.item.asset.thumbnailDataWithSize(
        const ThumbnailSize(300, 300),
      );
      if (data != null) {
        _ThumbnailCache.put(cacheKey, data);
      }
      if (mounted) {
        setState(() {
          _thumb = data;
          _loading = false;
          _failed = data == null;
        });
      }
    } catch (e) {
      // Previously an unhandled exception here (common for some video
      // assets) left `_loading` stuck at true forever, so the tile just
      // stayed blank - this is what made videos look like they "weren't
      // showing" in the grid. Now we surface a proper error state instead.
      debugPrint('Thumbnail load failed for ${widget.item.id}: $e');
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail
            _loading
                ? Container(color: Colors.grey.withOpacity(0.12))
                : (_thumb != null && !_failed)
                    ? Image.memory(_thumb!,
                        fit: BoxFit.cover, gaplessPlayback: true)
                    : Container(
                        color: Colors.grey.withOpacity(0.12),
                        child:
                            const Icon(Icons.broken_image, color: Colors.grey),
                      ),

            // Video badge & duration
            if (widget.item.isVideo) ...[
              // Dark gradient at bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 36,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
              ),
              // Play icon
              const Positioned(
                bottom: 6,
                left: 6,
                child:
                    Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
              ),
              // Duration
              if (widget.item.duration != null)
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Text(
                    widget.item.durationString,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                    ),
                  ),
                ),
            ],

            // GIF badge
            if (widget.item.type == MediaType.gif)
              const Positioned(
                top: 6,
                left: 6,
                child: _Badge(text: 'GIF'),
              ),

            // Selection overlay
            if (widget.isSelectionMode)
              Positioned(
                top: 6,
                right: 6,
                child: _SelectionCircle(isSelected: widget.isSelected),
              ),

            // Selected overlay tint
            if (widget.isSelected)
              Positioned.fill(
                child: Container(
                  color: MiTheme.miOrange.withOpacity(0.25),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectionCircle extends StatelessWidget {
  final bool isSelected;
  const _SelectionCircle({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? MiTheme.miOrange : Colors.transparent,
        border: Border.all(
          color: isSelected ? MiTheme.miOrange : Colors.white,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
          ),
        ],
      ),
      child: isSelected
          ? const Icon(Icons.check, color: Colors.white, size: 14)
          : null,
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
