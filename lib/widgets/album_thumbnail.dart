import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/album.dart';
import '../theme/theme.dart';
import 'package:photo_manager/photo_manager.dart';

class AlbumThumbnail extends StatefulWidget {
  final Album album;
  final VoidCallback onTap;

  const AlbumThumbnail({super.key, required this.album, required this.onTap});

  @override
  State<AlbumThumbnail> createState() => _AlbumThumbnailState();
}

class _AlbumThumbnailState extends State<AlbumThumbnail> {
  Uint8List? _thumb;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  Future<void> _loadThumb() async {
    if (widget.album.coverItem == null) return;
    final data = await widget.album.coverItem!.asset.thumbnailDataWithSize(
      const ThumbnailSize(400, 400),
    );
    if (mounted) setState(() => _thumb = data);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover image
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _thumb != null
                      ? Image.memory(_thumb!, fit: BoxFit.cover)
                      : Container(
                          color: isDark
                              ? MiTheme.miDarkCard
                              : const Color(0xFFEEEEEE),
                          child: Icon(
                            Icons.photo_library_outlined,
                            color: Colors.grey[400],
                            size: 40,
                          ),
                        ),
                  // Item count badge
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${widget.album.count}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Album name
          Text(
            widget.album.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${widget.album.count} items',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
