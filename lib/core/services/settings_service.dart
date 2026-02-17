import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _pinKey = 'user_pin';
  static const String _useBiometricKey = 'use_biometric';
  static const String _themeColorKey = 'theme_color';
  static const String _fontFamilyKey = 'font_family';
  static const String _fontSizeKey = 'font_size';
  static const String _isDarkModeKey = 'is_dark_mode';

  // Default values
  static const String defaultFontFamily = 'Roboto';
  static const double defaultFontSize = 14.0;
  static const int defaultThemeColor = 0xFF3F51B5; // Indigo

  // Available font families
  static const List<String> availableFonts = [
    'Roboto',
    'Arial',
    'Georgia',
    'Times New Roman',
    'Courier New',
    'Verdana',
    'Helvetica',
  ];

  // Available theme colors
  static const List<Color> themeColors = [
    Color(0xFF3F51B5), // Indigo
    Color(0xFFF44336), // Red
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xFF673AB7), // Deep Purple
    Color(0xFF2196F3), // Blue
    Color(0xFF03A9F4), // Light Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light Green
    Color(0xFFFFC107), // Amber
    Color(0xFFFF9800), // Orange
    Color(0xFFFF5722), // Deep Orange
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
  ];

  // Singleton instance
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  // PIN Management
  Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_pinKey);
  }

  Future<void> clearPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
  }

  // Biometric Management
  Future<void> setUseBiometric(bool useBiometric) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useBiometricKey, useBiometric);
  }

  Future<bool> getUseBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useBiometricKey) ?? false;
  }

  // Theme Color Management
  Future<void> setThemeColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeColorKey, color.value);
  }

  Future<Color> getThemeColor() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt(_themeColorKey);
    return colorValue != null ? Color(colorValue) : const Color(defaultThemeColor);
  }

  // Font Family Management
  Future<void> setFontFamily(String fontFamily) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontFamilyKey, fontFamily);
  }

  Future<String> getFontFamily() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fontFamilyKey) ?? defaultFontFamily;
  }

  // Font Size Management
  Future<void> setFontSize(double fontSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, fontSize);
  }

  Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fontSizeKey) ?? defaultFontSize;
  }

  // Dark Mode Management
  Future<void> setDarkMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isDarkModeKey, isDarkMode);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isDarkModeKey) ?? false;
  }

  // Get all settings at once
  Future<Map<String, dynamic>> getAllSettings() async {
    return {
      'pin': await getPin(),
      'useBiometric': await getUseBiometric(),
      'themeColor': await getThemeColor(),
      'fontFamily': await getFontFamily(),
      'fontSize': await getFontSize(),
      'isDarkMode': await getDarkMode(),
    };
  }

  // Reset all settings to default
  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeColorKey);
    await prefs.remove(_fontFamilyKey);
    await prefs.remove(_fontSizeKey);
    await prefs.remove(_isDarkModeKey);
    // Keep PIN and biometric settings for security
  }
}
