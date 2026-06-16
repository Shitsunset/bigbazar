import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../providers/favorites_providers.dart';
import '../../domain/entities/favorite_item.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final favoritesState = ref.watch(favoritesProvider);
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Если пользователь не авторизован, предлагаем войти
    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Избранное'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 80,
                  color: isDark ? AppColors.darkTextSecondary : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Войдите в аккаунт',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Чтобы добавлять товары в избранное',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Войти'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    // Если загружается
    if (favoritesState.isLoading && favoritesState.favorites == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Избранное'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Если ошибка
    if (favoritesState.error != null && favoritesState.favorites == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Избранное'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Ошибка загрузки',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  favoritesState.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.read(favoritesProvider.notifier).loadFavorites(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    final items = favoritesState.favorites?.items ?? [];
    
    // Если пользователь авторизован, но нет избранных товаров
    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Избранное'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite_border,
                size: 80,
                color: isDark ? AppColors.darkTextSecondary : Colors.grey[300],
              ),
              const SizedBox(height: 24),
              Text(
                'Нет избранных товаров',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Добавьте товары в избранное',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Показываем список избранных товаров
    return Scaffold(
      appBar: AppBar(
        title: Text('Избранное (${items.length})'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(favoritesProvider.notifier).loadFavorites(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _FavoriteItemCard(
              item: item,
              isLoading: favoritesState.isProductLoading(item.product.id),
              onRemove: () => ref.read(favoritesProvider.notifier).removeFavorite(item.product.id),
              onAddToCart: () => _addToCart(context, ref, item.product.id),
            );
          },
        ),
      ),
    );
  }
  
  Future<void> _addToCart(BuildContext context, WidgetRef ref, int productId) async {
    await ref.read(cartProvider.notifier).addToCart(productId);
    
    if (context.mounted) {
      final cartState = ref.read(cartProvider);
      if (cartState.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartState.error!),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Добавлено в корзину'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }
}

class _FavoriteItemCard extends StatelessWidget {
  final FavoriteItem item;
  final bool isLoading;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;
  
  const _FavoriteItemCard({
    required this.item,
    required this.isLoading,
    required this.onRemove,
    required this.onAddToCart,
  });
  
  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageUrl = product.mainImage?.url;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: InkWell(
        onTap: () => context.push('/product/${product.id}'),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Изображение
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.small),
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: isDark ? AppColors.darkTextSecondary : Colors.grey,
                            ),
                          ),
                        )
                      : Container(
                          color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            color: isDark ? AppColors.darkTextSecondary : Colors.grey,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Информация о товаре
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Название
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Цена
                    Text(
                      product.formattedPrice,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Наличие
                    Row(
                      children: [
                        Icon(
                          product.inStock ? Icons.check_circle : Icons.cancel,
                          size: 14,
                          color: product.inStock ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.inStock ? 'В наличии' : 'Нет в наличии',
                          style: TextStyle(
                            fontSize: 12,
                            color: product.inStock ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Кнопки
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: ElevatedButton(
                              onPressed: product.inStock ? onAddToCart : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.small),
                                ),
                              ),
                              child: const Text(
                                'В корзину',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: IconButton(
                            onPressed: isLoading ? null : onRemove,
                            style: IconButton.styleFrom(
                              backgroundColor: isDark 
                                  ? AppColors.darkSurfaceVariant 
                                  : Colors.grey[100],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.small),
                              ),
                            ),
                            icon: isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: isDark ? AppColors.darkTextSecondary : Colors.grey[600],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
