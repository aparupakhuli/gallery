import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:image_cropper/image_cropper.dart';
import '../models/media_item.dart';
import '../providers/gallery_provider.dart';
import '../providers/private_folder_provider.dart';
import 'video_player_screen.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../providers/favorite_provider.dart';

class PhotoViewerScreen extends StatefulWidget {
  final List<MediaItem> items;
  final int initialIndex;

  const PhotoViewerScreen({
    super.key,
    required this.items,
    required this.initialIndex,
  });

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;
  late AnimationController _controlsController;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.items.isEmpty ? 0 : widget.items.length - 1;
    _currentIndex = widget.initialIndex.clamp(0, maxIndex);
    _pageController = PageController(initialPage: _currentIndex);

    _controlsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0,
    );


    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controlsController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _controlsController.forward();
    } else {
      _controlsController.reverse();
    }
  }

  void _openVideo(MediaItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VideoPlayerScreen(item: item)),
    );
  }

  MediaItem get _current => widget.items[_currentIndex];

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.image_not_supported,
                  color: Colors.white54, size: 48),
              const SizedBox(height: 12),
              const Text('Nothing to display',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Go back')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final item = widget.items[index];
                return _MediaPage(
                  item: item,
                  onTapToggleControls: _toggleControls,
                  onOpenVideo: () => _openVideo(item),
                );
              },
            ),
          ),
          if (_showControls) _buildTopBar(),
          if (_showControls) _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          color: Colors.black45,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${_currentIndex + 1}/${widget.items.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        top: false,
        child: Container(
          height: 78,
          color: Colors.black.withValues(alpha: 0.55),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.share_outlined,
                label: "Share",
                onTap: _share,
              ),
              Consumer<FavoriteProvider>(
                builder: (context, favoriteProvider, child) {
                  final isFavorite = favoriteProvider.isFavorite(_current.id);
                  return _ActionButton(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    label: "Favorite",
                    onTap: _toggleFavorite,
                  );
                },
              ),
              _ActionButton(
                icon: Icons.edit_outlined,
                label: "Edit",
                onTap: _edit,
              ),
              _ActionButton(
                icon: Icons.delete_outline,
                label: "Delete",
                onTap: _delete,
              ),
              _ActionButton(
                icon: Icons.info_outline,
                label: "Info",
                onTap: _showInfo,
              ),
              _ActionButton(
                icon: Icons.more_vert,
                label: "More",
                onTap: _showOptions,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMediaInfo() {
    final item = _current;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (item.isVideo)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.videocam, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(item.durationString,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
            ),
          const Spacer(),
          Text(
            _formatDate(item.createDateTime),
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  void _share() async {
    final file = await _current.asset.file;
    if (file != null) {
      await Share.shareXFiles([XFile(file.path)]);
    }
  }

  void _toggleFavorite() async {
    try {
      final favoriteProvider = Provider.of<FavoriteProvider>(
        context,
        listen: false,
      );

      await favoriteProvider.toggleFavorite(_current.id);

      if (!mounted) return;

      final isFav = favoriteProvider.isFavorite(_current.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFav ? 'Added to Favorites' : 'Removed from Favorites',
          ),
        ),
      );

      setState(() {});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  void _edit() async {
    if (_current.isVideo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Editing is only available for photos')),
      );
      return;
    }

    final file = await _current.asset.file;
    if (file == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: file.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Edit Photo',
          toolbarColor: Colors.black,
          toolbarWidgetColor: Colors.white,
          backgroundColor: Colors.black,
        ),
        IOSUiSettings(title: 'Edit Photo'),
      ],
    );

    if (cropped != null) {
      await PhotoManager.editor.saveImageWithPath(
        cropped.path,
        title: _current.asset.title ?? 'edited_${_current.id}.jpg',
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Edited photo saved')));
      }
    }
  }

  void _delete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete photo?'),
        content: const Text('This photo will be moved to trash.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<GalleryProvider>(context, listen: false)
                  .deleteItems([_current.id]);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showInfo() async {
    final item = _current;
    final file = await item.asset.file;
    final path = file?.path ?? 'Unavailable';

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            _InfoRow('Date', _formatDateOnly(item.createDateTime)),
            _InfoRow('Time', _formatTimeOnly(item.createDateTime)),
            if (item.width != null)
              _InfoRow('Size', '${item.width} × ${item.height}'),
            if (item.isVideo) _InfoRow('Duration', item.durationString),
            _InfoRow('Type', item.mimeType ?? 'Unknown'),
            _InfoRow('Path', path),
          ],
        ),
      ),
    );
  }

  String _formatDateOnly(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatTimeOnly(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Share'),
            onTap: () {
              Navigator.pop(context);
              _share();
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Copy to clipboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.wallpaper),
            title: const Text('Set as wallpaper'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Move to Private Folder'),
            onTap: () async {
              Navigator.pop(context);
              Provider.of<PrivateFolderProvider>(context, listen: false)
                  .addToPrivate(_current);
              await Provider.of<GalleryProvider>(context, listen: false)
                  .loadMedia();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Moved to Private Folder')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _delete();
            },
          ),
        ],
      ),
    );
  }
}

// ====================== Supporting Widgets ======================

class _MediaPage extends StatefulWidget {
  final MediaItem item;
  final VoidCallback onTapToggleControls;
  final VoidCallback onOpenVideo;

  const _MediaPage({
    required this.item,
    required this.onTapToggleControls,
    required this.onOpenVideo,
  });

  @override
  State<_MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<_MediaPage> {
  @override
  Widget build(BuildContext context) {
    if (widget.item.isVideo) {
      return GestureDetector(
        onTap: widget.onOpenVideo,
        child: Container(
          color: Colors.black,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                FutureBuilder(
                  future: widget.item.asset
                      .thumbnailDataWithSize(const ThumbnailSize(1000, 1000)),
                  builder: (_, snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      return Image.memory(snapshot.data!,
                          fit: BoxFit.contain, width: double.infinity);
                    }
                    return const SizedBox.shrink();
                  },
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(36)),
                  child: const Icon(Icons.play_arrow,
                      color: Colors.white, size: 44),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: widget.onTapToggleControls,
      child: PhotoView.customChild(
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 4,
        heroAttributes: PhotoViewHeroAttributes(tag: widget.item.id),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
        child: AssetEntityImage(
          widget.item.asset,
          isOriginal: true,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image, color: Colors.white54, size: 64)),
        ),
        
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: TextStyle(color: Colors.grey[500], fontSize: 14))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
