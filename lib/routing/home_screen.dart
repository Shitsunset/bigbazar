import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../features/cart/presentation/providers/cart_providers.dart';
import '../features/cart/presentation/screens/cart_screen.dart';
import '../features/favorites/presentation/screens/favorites_screen.dart';
import '../features/products/presentation/screens/products_screen.dart';
import '../features/products/presentation/screens/categories_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import 'home_tab_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(homeTabIndexProvider);
    final cartState = ref.watch(cartProvider);
    final cartItemsCount = cartState.cart?.items.length ?? 0;
  
    final screens = const [
      ProductsScreen(),      // Главная (0)
      CategoriesScreen(),    // Каталог (1) - большие плитки категорий
      FavoritesScreen(),     // Избранное (2)
      CartScreen(),         // Корзина (3)
      ProfileScreen(),      // Профиль (4)
    ];
    
    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).bottomNavigationBarTheme.backgroundColor ?? 
                 (Theme.of(context).brightness == Brightness.dark
                     ? AppColors.darkSurface
                     : AppColors.lightSurface),
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[800]!
                  : Colors.grey[200]!,
              width: 0.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          minimum: EdgeInsets.zero,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: 60,
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom > 0 
                  ? 0 
                  : 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildNavItem(
                  context: context,
                  ref: ref,
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Главная',
                ),
                _buildNavItem(
                  context: context,
                  ref: ref,
                  index: 1,
                  icon: Icons.menu_outlined,
                  activeIcon: Icons.menu,
                  label: 'Каталог',
                ),
                _buildNavItem(
                  context: context,
                  ref: ref,
                  index: 2,
                  icon: Icons.favorite_border,
                  activeIcon: Icons.favorite,
                  label: 'Избранное',
                ),
                _buildNavItem(
                  context: context,
                  ref: ref,
                  index: 3,
                  icon: Icons.shopping_cart_outlined,
                  activeIcon: Icons.shopping_cart,
                  label: 'Корзина',
                  badge: cartItemsCount > 0 ? cartItemsCount : null,
                ),
                _buildNavItem(
                  context: context,
                  ref: ref,
                  index: 4,
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  static Widget _buildNavItem({
    required BuildContext context,
    required WidgetRef ref,
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    int? badge,
  }) {
    final currentIndex = ref.watch(homeTabIndexProvider);
    final isSelected = currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(homeTabIndexProvider.notifier).setTab(index);
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected 
                      ? const Color(0xFF6B1EFF) 
                      : (Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600]),
                  size: 24,
                ),
                if (badge != null)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4081),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        badge > 99 ? '99+' : badge.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected 
                      ? const Color(0xFF6B1EFF) 
                      : Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
