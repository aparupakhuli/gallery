import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/album_provider.dart';
import '../providers/gallery_provider.dart';
import '../models/album.dart';
import '../theme/theme.dart';
import '../widgets/album_thumbnail.dart';
import 'album_detail_screen.dart';

class AlbumsScreen extends StatefulWidget {
  const AlbumsScreen({super.key});

  @override
  State<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends State<AlbumsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer2<AlbumProvider, GalleryProvider>(
      builder: (context, albumProvider, galleryProvider, _) {
        final smartAlbums =
            albumProvider.getSmartAlbums(galleryProvider.allMedia);
        final albums = albumProvider.albums;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Albums'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _createAlbum(context),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {},
              ),
            ],
          ),
          body: albumProvider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: MiTheme.miOrange))
              : _buildContent(context, smartAlbums, albums),
        );
      },
    );
  }

  Widget _buildContent(
      BuildContext context, List<Album> smart, List<Album> albums) {
    return CustomScrollView(
      slivers: [
        // Smart albums section
        if (smart.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: _SectionHeader(title: 'Smart Albums'),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => AlbumThumbnail(
                  album: smart[i],
                  onTap: () => _openAlbum(ctx, smart[i]),
                ),
                childCount: smart.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
            ),
          ),
        ],

        // All albums section
        const SliverToBoxAdapter(
          child: _SectionHeader(title: 'My Albums'),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => AlbumThumbnail(
                album: albums[i],
                onTap: () => _openAlbum(ctx, albums[i]),
              ),
              childCount: albums.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  void _openAlbum(BuildContext context, Album album) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlbumDetailScreen(album: album),
      ),
    );
  }

  void _createAlbum(BuildContext context) {
    // Show create album dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Album'),
        content: const TextField(
          decoration: InputDecoration(hintText: 'Album name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Create', style: TextStyle(color: MiTheme.miOrange)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    );
  }
}
