import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/settings_service.dart';

class AppTheme {
  // Color palette for smart grids
  static const List<Color> noteCardColors = [
    Color(0xFFFFE4E1), // Misty Rose
    Color(0xFFE0F2F1), // Light Teal
    Color(0xFFFFF8E1), // Light Yellow
    Color(0xFFF3E5F5), // Light Purple
    Color(0xFFE8F5E9), // Light Green
    Color(0xFFE3F2FD), // Light Blue
    Color(0xFFFFF3E0), // Light Orange
    Color(0xFFFCE4EC), // Light Pink
    Color(0xFFE0F7FA), // Cyan
    Color(0xFFF1F8E9), // Lime
  ];

  // Default theme color
  static const Color defaultPrimaryColor = Color(0xFF3F51B5); // Indigo

  // Generate dynamic theme based on settings
  static Future<ThemeData> getDynamicTheme() async {
    final settingsService = SettingsService();
    final primaryColor = await settingsService.getThemeColor();
    final fontFamily = await settingsService.getFontFamily();
    final fontSize = await settingsService.getFontSize();
    final isDarkMode = await settingsService.getDarkMode();

    return _generateTheme(
      primaryColor: primaryColor,
      fontFamily: fontFamily,
      baseFontSize: fontSize,
      isDarkMode: isDarkMode,
    );
  }

  // Generate theme with specific parameters
  static ThemeData generateTheme({
    Color? primaryColor,
    String? fontFamily,
    double? baseFontSize,
    bool isDarkMode = false,
  }) {
    return _generateTheme(
      primaryColor: primaryColor ?? defaultPrimaryColor,
      fontFamily: fontFamily ?? 'Roboto',
      baseFontSize: baseFontSize ?? 14.0,
      isDarkMode: isDarkMode,
    );
  }

  static ThemeData _generateTheme({
    required Color primaryColor,
    required String fontFamily,
    required double baseFontSize,
    required bool isDarkMode,
  }) {
    final brightness = isDarkMode ? Brightness.dark : Brightness.light;
    final backgroundColor = isDarkMode ? const Color(0xFF121212) : Colors.white;
    final surfaceColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : const Color(0xFF2C3E50);
    final secondaryTextColor = isDarkMode ? Colors.grey[400]! : const Color(0xFF546E7A);

    // Create MaterialColor from primary color
    final materialColor = _createMaterialColor(primaryColor);

    return ThemeData(
      brightness: brightness,
      primarySwatch: materialColor,
      scaffoldBackgroundColor: backgroundColor,
      fontFamily: fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: primaryColor,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        color: surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      iconTheme: IconThemeData(
        color: primaryColor,
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(
          fontSize: baseFontSize + 6,
          fontWeight: FontWeight.bold,
          color: textColor,
          fontFamily: fontFamily,
        ),
        titleMedium: TextStyle(
          fontSize: baseFontSize + 2,
          fontWeight: FontWeight.w600,
          color: textColor,
          fontFamily: fontFamily,
        ),
        bodyLarge: TextStyle(
          fontSize: baseFontSize + 2,
          color: textColor,
          fontFamily: fontFamily,
        ),
        bodyMedium: TextStyle(
          fontSize: baseFontSize,
          color: secondaryTextColor,
          fontFamily: fontFamily,
        ),
        bodySmall: TextStyle(
          fontSize: baseFontSize - 2,
          color: isDarkMode ? Colors.grey[500]! : const Color(0xFF78909C),
          fontFamily: fontFamily,
        ),
      ),
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: materialColor,
        brightness: brightness,
      ).copyWith(
        secondary: primaryColor,
        surface: surfaceColor,
        background: backgroundColor,
      ),
    );
  }

  // Create MaterialColor from single color
  static MaterialColor _createMaterialColor(Color color) {
    final strengths = <double>[.05];
    final swatch = <int, Color>{};
    final r = color.red;
    final g = color.green;
    final b = color.blue;

    for (var i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }

    for (final strength in strengths) {
      final ds = 0.5 - strength;
      final newR = r + ((ds < 0 ? r : (255 - r)) * ds).round();
      final newG = g + ((ds < 0 ? g : (255 - g)) * ds).round();
      final newB = b + ((ds < 0 ? b : (255 - b)) * ds).round();
      swatch[(strength * 1000).round()] = Color.fromRGBO(newR, newG, newB, 1);
    }

    return MaterialColor(color.value, swatch);
  }


  // Legacy static theme for backward compatibility
  static ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.indigo,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.indigo,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.indigo,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    cardTheme: const CardThemeData(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    iconTheme: const IconThemeData(
      color: Colors.indigo,
    ),
    textTheme: TextTheme(
      titleLarge: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2C3E50),
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF2C3E50),
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        color: Color(0xFF546E7A),
      ),
      bodySmall: const TextStyle(
        fontSize: 12,
        color: Color(0xFF78909C),
      ),
    ),
  );


  // Animation durations
  static const Duration quickAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // Card shadows
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> cardShadowPressed = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 12,
      offset: const Offset(0, 6),
    ),
  ];
}
