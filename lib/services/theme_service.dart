import 'package:flutter/material.dart';
import 'storage_service.dart';

/// ألوان وتصميم تطبيق Studio - استوديو (أخضر نعناعي + أزرق سماوي + أبيض)
class AppColors {
  static const Color mintGreen = Color(0xFF10B981);
  static const Color mintLight = Color(0xFF34D399);
  static const Color mintSoft = Color(0xFFD1FAE5);
  static const Color skyBlue = Color(0xFF0EA5E9);
  static const Color skyLight = Color(0xFF38BDF8);
  static const Color skySoft = Color(0xFFE0F2FE);

  static const Color lightBackground = Color(0xFFF6FCFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightSubtext = Color(0xFF64748B);

  static const Color darkBackground = Color(0xFF09121B);
  static const Color darkSurface = Color(0xFF111E2C);
  static const Color darkCard = Color(0xFF172738);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSubtext = Color(0xFF94A3B8);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [mintGreen, skyBlue],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

/// خدمة إدارة المظهر (الوضع الفاتح والوضع الليلي) مع حفظ التفضيل في Hive
class ThemeService extends ChangeNotifier {
  ThemeService(this._storageService) {
    _themeMode = _storageService.getThemeMode();
  }

  final StorageService _storageService;
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _storageService.saveThemeMode(_themeMode);
    notifyListeners();
  }

  ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.mintGreen,
        primary: AppColors.mintGreen,
        secondary: AppColors.skyBlue,
        surface: AppColors.lightSurface,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.lightText,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.mintGreen.withOpacity(0.12)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.mintGreen.withOpacity(0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.mintGreen);
          }
          return const IconThemeData(color: AppColors.lightSubtext);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.mintGreen,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: AppColors.lightSubtext,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }

  ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.mintLight,
        primary: AppColors.mintLight,
        secondary: AppColors.skyLight,
        surface: AppColors.darkSurface,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.darkText,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.skyLight.withOpacity(0.14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.mintLight.withOpacity(0.20),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.mintLight);
          }
          return const IconThemeData(color: AppColors.darkSubtext);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.mintLight,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: AppColors.darkSubtext,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }
}
