import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/splash_screen.dart';
import 'services/gallery_service.dart';
import 'services/ml_service.dart';
import 'services/storage_service.dart';
import 'services/studio_controller.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');

  final storageService = StorageService();
  await storageService.init();

  final themeService = ThemeService(storageService);
  final galleryService = GalleryService();
  final mlService = MlService(storageService);
  final studioController = StudioController(
    storageService: storageService,
    galleryService: galleryService,
    mlService: mlService,
  );

  runApp(
    StudioApp(
      controller: studioController,
      themeService: themeService,
    ),
  );
}

class StudioApp extends StatelessWidget {
  const StudioApp({
    super.key,
    required this.controller,
    required this.themeService,
  });

  final StudioController controller;
  final ThemeService themeService;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, _) {
        return MaterialApp(
          title: 'Studio - استوديو',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: themeService.lightTheme,
          darkTheme: themeService.darkTheme,
          themeMode: themeService.themeMode,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SplashScreen(
            controller: controller,
            themeService: themeService,
          ),
        );
      },
    );
  }
}
