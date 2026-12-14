import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool('dark_mode') ?? false;

      mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
    } catch (e) {
      debugPrint('Erreur de chargement du theme: $e');
    }
  }

  static Future<void> setDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setBool('dark_mode', enabled);

    if (!saved) {
      throw Exception('Erreur de sauvegarde du theme');
    }

    mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }
}
