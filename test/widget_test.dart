
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gallery/main.dart';
import 'package:gallery/providers/gallery_provider.dart';
import 'package:gallery/providers/album_provider.dart';
import 'package:gallery/providers/settings_provider.dart';
import 'package:gallery/providers/private_folder_provider.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
          ChangeNotifierProvider(create: (_) => GalleryProvider()),
          ChangeNotifierProvider(create: (_) => AlbumProvider()),
          ChangeNotifierProvider(create: (_) => PrivateFolderProvider()),
        ],
        child: const MiGalleryApp(),
      ),
    );
    expect(find.byType(MiGalleryApp), findsOneWidget);
  });
}
