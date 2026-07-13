import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/gallery_provider.dart';
import '../models/media_item.dart';
import '../theme/theme.dart';
import '../widgets/media_thumbnail.dart';
import 'photo_viewer_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<GalleryProvider>(
      builder: (ctx, provider, _) {
        if (provider.state == GalleryLoadState.loaded &&
            provider.allMedia.isNotEmpty) {
          return _buildExplore(ctx, provider);
        }
        return const Scaffold(
          body:
              Center(child: CircularProgressIndicator(color: MiTheme.miOrange)),
        );
      },
    );
  }

  Widget _buildExplore(BuildContext context, GalleryProvider provider) {
    final allMedia = provider.allMedia;
    final memories = _buildMemories(allMedia);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: CustomScrollView(
        slivers: [
          // Highlights / On This Day section
          const SliverToBoxAdapter(
            child: _SectionTitle(title: 'Highlights'),
          ),
          SliverToBoxAdapter(
            child: _HighlightsCarousel(items: allMedia.take(10).toList()),
          ),

          // Memories
          if (memories.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: _SectionTitle(title: 'Memories'),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _MemoryCard(
                    title: memories[i].title,
                    items: memories[i].items,
                    color: memories[i].color,
                    onTap: () => _openMemory(ctx, memories[i]),
                  ),
                  childCount: memories.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.8,
                ),
              ),
            ),
          ],

          // Recent screenshots
          const SliverToBoxAdapter(
            child: _SectionTitle(title: 'Recent Screenshots'),
          ),
          SliverToBoxAdapter(
            child: _HorizontalStrip(
              items: allMedia
                  .where((m) =>
                      m.asset.title?.toLowerCase().contains('screenshot') ==
                      true)
                  .take(20)
                  .toList(),
              onItemTap: (item, index) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PhotoViewerScreen(
                      items: allMedia.toList(),
                      initialIndex: allMedia.indexOf(item),
                    ),
                  ),
                );
              },
            ),
          ),

          // Videos section
          const SliverToBoxAdapter(
            child: _SectionTitle(title: 'Videos'),
          ),
          SliverToBoxAdapter(
            child: _HorizontalStrip(
              items: allMedia.where((m) => m.isVideo).take(15).toList(),
              onItemTap: (item, index) {},
              tall: true,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  List<_Memory> _buildMemories(List<MediaItem> allMedia) {
    if (allMedia.isEmpty) return [];

    final memories = <_Memory>[];
    final now = DateTime.now();
    final colors = [
      const Color(0xFFFF6900),
      const Color(0xFF4A90E2),
      const Color(0xFF7ED321),
      const Color(0xFFD0021B),
      const Color(0xFF9013FE),
    ];

    // This year
    final thisYear = allMedia
        .where((m) => m.createDateTime.year == now.year)
        .take(20)
        .toList();
    if (thisYear.length >= 4) {
      memories.add(_Memory(
        title: '${now.year}',
        items: thisYear,
        color: colors[0],
      ));
    }

    // Last year
    final lastYear = allMedia
        .where((m) => m.createDateTime.year == now.year - 1)
        .take(20)
        .toList();
    if (lastYear.length >= 4) {
      memories.add(_Memory(
        title: '${now.year - 1}',
        items: lastYear,
        color: colors[1],
      ));
    }

    return memories;
  }

  void _openMemory(BuildContext context, _Memory memory) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoViewerScreen(
          items: memory.items,
          initialIndex: 0,
        ),
      ),
    );
  }
}

class _Memory {
  final String title;
  final List<MediaItem> items;
  final Color color;
  _Memory({required this.title, required this.items, required this.color});
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          TextButton(
            onPressed: () {},
            child: const Text('See all',
                style: TextStyle(color: MiTheme.miOrange)),
          ),
        ],
      ),
    );
  }
}

class _HighlightsCarousel extends StatefulWidget {
  final List<MediaItem> items;
  const _HighlightsCarousel({required this.items});

  @override
  State<_HighlightsCarousel> createState() => _HighlightsCarouselState();
}

class _HighlightsCarouselState extends State<_HighlightsCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.85);
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (_, i) {
              final item = widget.items[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FutureBuilder(
                    future: item.asset.thumbnailDataWithSize(
                      const ThumbnailSize(600, 400),
                    ),
                    builder: (_, snap) {
                      if (snap.hasData) {
                        return Image.memory(snap.data!,
                            fit: BoxFit.cover, width: double.infinity);
                      }
                      return Container(color: Colors.grey[200]);
                    },
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.items.length.clamp(0, 8),
            (i) => Container(
              width: i == _page ? 16 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i == _page
                    ? MiTheme.miOrange
                    : Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HorizontalStrip extends StatelessWidget {
  final List<MediaItem> items;
  final Function(MediaItem, int) onItemTap;
  final bool tall;

  const _HorizontalStrip({
    required this.items,
    required this.onItemTap,
    this.tall = false,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text('No items', style: TextStyle(color: Colors.grey)),
      );
    }

    final h = tall ? 160.0 : 120.0;

    return SizedBox(
      height: h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return GestureDetector(
            onTap: () => onItemTap(item, i),
            child: Container(
              width: h * (item.aspectRatio == 1.0 ? 1.0 : 0.75),
              margin: const EdgeInsets.only(right: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child:
                    MediaThumbnail(item: item, onTap: () => onItemTap(item, i)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  final String title;
  final List<MediaItem> items;
  final Color color;
  final VoidCallback onTap;

  const _MemoryCard({
    required this.title,
    required this.items,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Cover image
            FutureBuilder(
              future: items.first.asset.thumbnailDataWithSize(
                const ThumbnailSize(400, 500),
              ),
              builder: (_, snap) {
                if (snap.hasData) {
                  return Image.memory(snap.data!, fit: BoxFit.cover);
                }
                return Container(color: color.withOpacity(0.3));
              },
            ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.65),
                  ],
                ),
              ),
            ),
            // Title
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${items.length} photos',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
