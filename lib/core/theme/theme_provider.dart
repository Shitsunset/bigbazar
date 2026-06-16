import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Провайдер для управления темой приложения
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);
  
  /// Переключить на светлую тему
  void setLightMode() {
    state = ThemeMode.light;
  }
  
  /// Переключить на темную тему
  void setDarkMode() {
    state = ThemeMode.dark;
  }
  
  /// Использовать системную тему
  void setSystemMode() {
    state = ThemeMode.system;
  }
  
  /// Переключить между светлой и темной темой
  void toggleTheme(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}



