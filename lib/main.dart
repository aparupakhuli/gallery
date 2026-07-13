import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gallery/providers/photo_manager.dart';
import 'package:provider/provider.dart';
import 'providers/gallery_provider.dart';
import 'providers/album_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/private_folder_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/main_screen.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
        ChangeNotifierProvider(create: (_) => MediaManager()),
        ChangeNotifierProvider(create: (_) => AlbumProvider()),
        ChangeNotifierProvider(create: (_) => PrivateFolderProvider()),
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider()..loadFavorites(),
        ),
      ],
      child: const MiGalleryApp(),
    ),
  );
}

class MiGalleryApp extends StatelessWidget {
  const MiGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'Gallery',
      debugShowCheckedModeBanner: false,
      theme: MiTheme.lightTheme,
      darkTheme: MiTheme.darkTheme,
      themeMode: settings.themeMode,
      home: const MainScreen(),
    );
  }
}
