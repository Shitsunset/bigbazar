import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../routing/home_tab_provider.dart';
import '../providers/product_providers.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesState = ref.watch(categoriesProvider);
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Каталог',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF6B1EFF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: categoriesState.when(
        data: (categories) {
          final dataIsDark = Theme.of(context).brightness == Brightness.dark;
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: dataIsDark ? AppColors.darkTextSecondary : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Категории не найдены',
                    style: TextStyle(
                      fontSize: 16,
                      color: dataIsDark ? AppColors.darkTextSecondary : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }
          
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _buildCategoryTile(context, ref, category.id, category.name, dataIsDark);
            },
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            color: const Color(0xFF6B1EFF),
          ),
        ),
        error: (error, stack) {
          final errorIsDark = Theme.of(context).brightness == Brightness.dark;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: errorIsDark ? AppColors.darkTextSecondary : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Ошибка загрузки категорий',
                  style: TextStyle(
                    fontSize: 16,
                    color: errorIsDark ? AppColors.darkTextSecondary : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    ref.invalidate(categoriesProvider);
                  },
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildCategoryTile(BuildContext context, WidgetRef ref, int categoryId, String categoryName, bool isDark) {
    // Цвета для категорий - светлые для светлой темы, темные для темной
    final lightColors = [
      const LinearGradient(
        colors: [Color(0xFFFFE5E5), Color(0xFFFFCCCC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFE5F0FF), Color(0xFFCCE0FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFFFF5E5), Color(0xFFFFEBCC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFE5FFE5), Color(0xFFCCFFCC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFF5E5FF), Color(0xFFEBCCFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFFFE5F5), Color(0xFFFFCCEB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ];
    
    final darkColors = [
      const LinearGradient(
        colors: [Color(0xFF2A1F1F), Color(0xFF1A0F0F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF1F252A), Color(0xFF0F151A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF2A251F), Color(0xFF1A150F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF1F2A1F), Color(0xFF0F1A0F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF251F2A), Color(0xFF150F1A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF2A1F25), Color(0xFF1A0F15)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ];
    
    final gradient = isDark 
        ? darkColors[categoryId % darkColors.length]
        : lightColors[categoryId % lightColors.length];
    
    return GestureDetector(
      onTap: () {
        // Переключаемся на главную вкладку и устанавливаем фильтр по категории
        ref.read(homeTabIndexProvider.notifier).setTab(HomeTabNotifier.home);
        ref.read(productsProvider.notifier).setCategory(categoryId);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Декоративные элементы
            Positioned(
              right: -20,
              bottom: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark 
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ),
            Positioned(
              left: -10,
              top: -10,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.2),
                ),
              ),
            ),
            
            // Контент
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Иконка категории
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getCategoryIcon(categoryName),
                        size: 28,
                        color: const Color(0xFF6B1EFF),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Название категории
                    Text(
                      categoryName,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkText
                            : const Color(0xFF333333),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    
    if (name.contains('электрон') || name.contains('техник')) {
      return Icons.devices;
    } else if (name.contains('одежд') || name.contains('мод')) {
      return Icons.checkroom;
    } else if (name.contains('обувь')) {
      return Icons.shopping_bag;
    } else if (name.contains('дом') || name.contains('интерьер')) {
      return Icons.home;
    } else if (name.contains('красот') || name.contains('косметик')) {
      return Icons.face;
    } else if (name.contains('спорт') || name.contains('фитнес')) {
      return Icons.fitness_center;
    } else if (name.contains('игрушк') || name.contains('детск')) {
      return Icons.toys;
    } else if (name.contains('книг')) {
      return Icons.book;
    } else if (name.contains('продукт') || name.contains('еда')) {
      return Icons.restaurant;
    } else if (name.contains('авто')) {
      return Icons.directions_car;
    } else {
      return Icons.category;
    }
  }
}

