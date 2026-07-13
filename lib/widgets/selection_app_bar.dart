import 'package:flutter/material.dart';
import '../providers/gallery_provider.dart';
import '../theme/theme.dart';

class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GalleryProvider provider;

  const SelectionAppBar({super.key, required this.provider});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: MiTheme.miOrange.withOpacity(0.1),
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: provider.clearSelection,
      ),
      title: Text(
        '${provider.selectedCount} selected',
        style: const TextStyle(
          color: MiTheme.miOrange,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        TextButton(
          onPressed: provider.selectAll,
          child: const Text(
            'All',
            style: TextStyle(color: MiTheme.miOrange),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: provider.hasSelection ? () => _share(context) : null,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed:
              provider.hasSelection ? () => _confirmDelete(context) : null,
        ),
        PopupMenuButton<String>(
          onSelected: (v) {},
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'move', child: Text('Move to album')),
            PopupMenuItem(value: 'copy', child: Text('Copy to album')),
            PopupMenuItem(value: 'fav', child: Text('Add to favorites')),
          ],
        ),
      ],
    );
  }

  void _share(BuildContext context) async {
    // Share selected items
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete ${provider.selectedCount} items?'),
        content: const Text('These items will be moved to trash.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteSelected();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
