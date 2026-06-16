import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onAddToCart;
  final VoidCallback? onFavorite;
  final bool isFavorite;
  final bool isFavoriteLoading;
  
  const ProductCard({
    super.key,
    required this.product,
    this.onAddToCart,
    this.onFavorite,
    this.isFavorite = false,
    this.isFavoriteLoading = false,
  });
  
  String? get _mainImageUrl {
    if (product.files.isEmpty) return null;
    final mainFile = product.files.firstWhere(
      (f) => f.isMain,
      orElse: () => product.files.first,
    );
    return mainFile.url;
  }
  
  // Генерируем случайную скидку для демонстрации
  int get _discount {
    final hash = product.id.hashCode;
    if (hash % 3 == 0) return 0;
    return 10 + (hash % 50);
  }
  
  double get _oldPrice {
    if (_discount == 0) return product.price;
    return product.price * 100 / (100 - _discount);
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Изображение с бейджами
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  // Изображение
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.medium),
                    ),
                    child: _mainImageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: _mainImageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (context, url) => Container(
                              color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: isDark ? AppColors.darkTextSecondary : Colors.grey,
                                size: 40,
                              ),
                            ),
                          )
                        : Container(
                            color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                            child: Center(
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                color: isDark ? AppColors.darkTextSecondary : Colors.grey,
                                size: 40,
                              ),
                            ),
                          ),
                  ),
                  
                  // Скидка
                  if (_discount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: Text(
                          '-$_discount%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  
                  // Избранное
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: isFavoriteLoading ? null : onFavorite,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isFavorite
                              ? AppColors.error.withOpacity(0.15)
                              : (isDark ? AppColors.darkSurface : Colors.white).withOpacity(0.9),
                          shape: BoxShape.circle,
                          border: isFavorite 
                              ? Border.all(color: AppColors.error, width: 1.5)
                              : null,
                        ),
                        child: isFavoriteLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.error,
                                ),
                              )
                            : AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(scale: animation, child: child);
                                },
                                child: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  key: ValueKey(isFavorite),
                                  color: isFavorite 
                                      ? AppColors.error 
                                      : (isDark ? AppColors.darkTextSecondary : Colors.grey[600]),
                                  size: 18,
                                ),
                              ),
                      ),
                    ),
                  ),
                  
                  // В наличии / Нет в наличии
                  if (product.stockQuantity == 0)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        color: Colors.black54,
                        child: const Text(
                          'Нет в наличии',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Информация о товаре
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Цена
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${product.price.toStringAsFixed(0)} ₽',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (_discount > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            '${_oldPrice.toStringAsFixed(0)} ₽',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : Colors.grey[500],
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Название
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkText : Colors.grey[800],
                          height: 1.2,
                        ),
                      ),
                    ),
                    
                    // Рейтинг и отзывы
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          product.rating?.toStringAsFixed(1) ?? '0.0',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.darkText : Colors.black,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${product.countReviews})',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextSecondary : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Кнопка "В корзину"
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: product.stockQuantity > 0 ? onAddToCart : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: product.stockQuantity > 0 
                              ? AppColors.primary
                              : (isDark ? AppColors.darkBorder : Colors.grey[300]),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.small),
                          ),
                        ),
                        child: const Text(
                          'В корзину',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
}
