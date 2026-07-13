import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../models/media_item.dart';
import '../theme/theme.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/permission_denied_view.dart';
import '../widgets/empty_gallery_view.dart';
import '../widgets/selection_app_bar.dart';
import 'photo_viewer_screen.dart';
import '../providers/photo_manager.dart';

class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key});

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // Load gallery after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GalleryProvider>().loadMedia();
      context.read<MediaManager>().loadMedia();
    });

    _scrollController.addListener(() {
      final show = _scrollController.offset > 300;
      if (show != _showScrollToTop) {
        setState(() => _showScrollToTop = show);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<GalleryProvider>(
      builder: (context, provider, _) {
        return Consumer<MediaManager>(builder: (context, photoProvider, _) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: provider.isSelectionMode
                ? SelectionAppBar(provider: provider)
                : _buildAppBar(context, provider),
            body: _buildBody(context, provider, photoProvider),
            floatingActionButton: _showScrollToTop
                ? FloatingActionButton.small(
                    onPressed: () => _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                    ),
                    backgroundColor: MiTheme.miOrange,
                    child: const Icon(Icons.arrow_upward, color: Colors.white),
                  )
                : null,
          );
        });
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, GalleryProvider provider) {
    return AppBar(
      title: const Text('Gallery'),
      actions: [
        // Filter chips row
        _FilterChips(provider: provider),
        // Grid toggle
        IconButton(
          icon: Icon(_gridIcon(provider.gridViewType)),
          onPressed: () => _cycleGridView(provider),
          tooltip: 'Change view',
        ),
        // Search
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => _showSearch(context),
        ),
        // More menu
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) => _handleMenu(context, provider, value),
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'select', child: Text('Select')),
            const PopupMenuItem(value: 'slideshow', child: Text('Slideshow')),
            const PopupMenuItem(value: 'settings', child: Text('Settings')),
          ],
        ),
      ],
    );
  }

  IconData _gridIcon(GridViewType type) {
    switch (type) {
      case GridViewType.small:
        return Icons.grid_on;
      case GridViewType.medium:
        return Icons.grid_view;
      case GridViewType.large:
        return Icons.view_module;
      case GridViewType.day:
        return Icons.view_comfy;
    }
  }

  void _cycleGridView(GalleryProvider provider) {
    final types = GridViewType.values;
    final nextIndex = (types.indexOf(provider.gridViewType) + 1) % types.length;
    provider.setGridViewType(types[nextIndex]);
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _GallerySearchDelegate(
        context.read<GalleryProvider>(),
      ),
    );
  }

  void _handleMenu(BuildContext context, GalleryProvider p, String val) {
    switch (val) {
      case 'select':
        p.toggleSelectionMode();
        break;
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
    }
  }

  Widget _buildBody(BuildContext context, GalleryProvider provider,
      MediaManager mediaProvider) {
    switch (provider.state) {
      case GalleryLoadState.loading:
        return const _LoadingGrid();
      case GalleryLoadState.denied:
        return const PermissionDeniedView();
      case GalleryLoadState.error:
        return _ErrorView(onRetry: provider.loadMedia);
      case GalleryLoadState.loaded:
        if (provider.allMedia.isEmpty) return const EmptyGalleryView();
        return _buildMediaGrid(context, provider, mediaProvider);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMediaGrid(BuildContext context, GalleryProvider provider,
      MediaManager mediaProvider) {
    final mediaByDate = provider.mediaByDate;
    final dates = mediaByDate.keys.toList();
    print(mediaProvider.allMedia);
    return ListView.builder(
      itemBuilder: (BuildContext ctx, int index) {
        return ListTile(
          leading: Image.network(mediaProvider.allMedia[index].relativePath!),
          title: Text("Sample"),
        );
      },
      itemCount: mediaProvider.allMedia.length,
    );

    // return CustomScrollView(
    //   controller: _scrollController,
    //   slivers: [
    //     for (final date in dates) ...[
    //       SliverToBoxAdapter(
    //         child: _DateHeader(date: date, count: mediaByDate[date]!.length),
    //       ),
    //       _MediaGridSliver(
    //         items: mediaByDate[date]!,
    //         crossAxisCount: provider.crossAxisCount,
    //         provider: provider,
    //       ),
    //     ],
    //     const SliverToBoxAdapter(child: SizedBox(height: 80)),
    //   ],
    // );
  }
}

class _FilterChips extends StatelessWidget {
  final GalleryProvider provider;
  const _FilterChips({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _Chip(
            label: 'All',
            isSelected: provider.activeFilter == MediaFilter.all,
            onTap: () => provider.setFilter(MediaFilter.all),
          ),
          _Chip(
            label: 'Photos',
            isSelected: provider.activeFilter == MediaFilter.photos,
            onTap: () => provider.setFilter(MediaFilter.photos),
          ),
          _Chip(
            label: 'Videos',
            isSelected: provider.activeFilter == MediaFilter.videos,
            onTap: () => provider.setFilter(MediaFilter.videos),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? MiTheme.miOrange.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? MiTheme.miOrange : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? MiTheme.miOrange : Colors.grey[600],
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  final String date;
  final int count;

  const _DateHeader({required this.date, required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            date,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          Text(
            '$count items',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaGridSliver extends StatelessWidget {
  final List<MediaItem> items;
  final int crossAxisCount;
  final GalleryProvider provider;

  const _MediaGridSliver({
    required this.items,
    required this.crossAxisCount,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            return MediaThumbnail(
              item: item,
              isSelected: provider.isSelected(item),
              isSelectionMode: provider.isSelectionMode,
              onTap: () => _onTap(context, item, index, provider),
              onLongPress: () => provider.enterSelectionMode(item),
            );
          },
          childCount: items.length,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
      ),
    );
  }

  void _onTap(
      BuildContext ctx, MediaItem item, int index, GalleryProvider provider) {
    if (provider.isSelectionMode) {
      provider.toggleItemSelection(item);
    } else {
      Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => PhotoViewerScreen(
            items: provider.allMedia,
            initialIndex: provider.allMedia.indexOf(item),
          ),
        ),
      );
    }
  }
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: 30,
      itemBuilder: (_, __) => Container(
        color: Colors.grey.withOpacity(0.15),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text('Failed to load media'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(backgroundColor: MiTheme.miOrange),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// Search delegate
class _GallerySearchDelegate extends SearchDelegate<MediaItem?> {
  final GalleryProvider provider;
  _GallerySearchDelegate(this.provider);

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    final results = provider.allMedia.where((m) {
      final title = m.asset.title?.toLowerCase() ?? '';
      return title.contains(query.toLowerCase());
    }).toList();

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No results for "$query"'),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: results.length,
      itemBuilder: (ctx, i) => MediaThumbnail(
        item: results[i],
        onTap: () {},
      ),
    );
  }
}
