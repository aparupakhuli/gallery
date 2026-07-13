import 'package:flutter/material.dart';
import '../models/album.dart';
import '../models/media_item.dart';
import '../widgets/media_thumbnail.dart';
import 'photo_viewer_screen.dart';

class AlbumDetailScreen extends StatelessWidget {
  final Album album;

  const AlbumDetailScreen({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(album.name),
            Text(
              '${album.count} items',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(2),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: album.items.length,
        itemBuilder: (ctx, i) {
          final item = album.items[i];
          return MediaThumbnail(
            item: item,
            onTap: () => _openViewer(ctx, item, i),
          );
        },
      ),
    );
  }

  void _openViewer(BuildContext ctx, MediaItem item, int index) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => PhotoViewerScreen(
          items: album.items,
          initialIndex: index,
        ),
      ),
    );
  }
}
