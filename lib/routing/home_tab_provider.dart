import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider для управления текущей вкладкой в HomeScreen
final homeTabIndexProvider = StateNotifierProvider<HomeTabNotifier, int>((ref) {
  return HomeTabNotifier();
});

class HomeTabNotifier extends StateNotifier<int> {
  HomeTabNotifier() : super(0);
  
  void setTab(int index) {
    state = index;
  }
  
  // Константы для удобства
  static const int home = 0;        // Главная
  static const int catalog = 1;     // Каталог
  static const int favorites = 2;  // Избранное
  static const int cart = 3;       // Корзина
  static const int profile = 4;    // Профиль
}

