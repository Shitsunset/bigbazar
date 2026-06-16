import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../../../reviews/presentation/providers/review_providers.dart';
import '../../../reviews/presentation/widgets/review_list.dart';
import '../providers/product_providers.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final int productId;
  
  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailsProvider(productId));
    final favoritesState = ref.watch(favoritesProvider);
    final isFavorite = favoritesState.isFavorite(productId);
    final isLoadingFavorite = favoritesState.isProductLoading(productId);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали товара'),
        actions: [
          IconButton(
            onPressed: isLoadingFavorite
                ? null
                : () async {
                    final user = ref.read(authStateProvider).user;
                    if (user == null) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Войдите в аккаунт для добавления в избранное'),
                            backgroundColor: AppColors.error,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.small),
                            ),
                          ),
                        );
                      }
                      return;
                    }
                    await ref.read(favoritesProvider.notifier).toggleFavorite(productId);
                  },
            icon: isLoadingFavorite
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.error : null,
                  ),
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Gallery
                SizedBox(
                  height: 300,
                  child: product.files.isEmpty
                      ? const Center(
                          child: Icon(Icons.image_not_supported, size: 64),
                        )
                      : PageView.builder(
                          itemCount: product.files.length,
                          itemBuilder: (context, index) {
                            return CachedNetworkImage(
                              imageUrl: product.files[index].url,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.broken_image, size: 64),
                            );
                          },
                        ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      // Rating
                      if (product.rating != null && product.rating! > 0)
                        Row(
                          children: [
                            RatingBarIndicator(
                              rating: product.rating!,
                              itemBuilder: (context, _) => const Icon(
                                Icons.star,
                                color: Colors.amber,
                              ),
                              itemCount: 5,
                              itemSize: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${product.rating!.toStringAsFixed(1)} (${product.countReviews} отзывов)',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      
                      const SizedBox(height: AppConstants.defaultPadding),
                      
                      // Price
                      Text(
                        product.formattedPrice,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      // Stock
                      Row(
                        children: [
                          Icon(
                            product.inStock ? Icons.check_circle : Icons.cancel,
                            color: product.inStock ? Colors.green : Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.inStock
                                ? 'В наличии: ${product.stockQuantity} шт.'
                                : 'Нет в наличии',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: product.inStock ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppConstants.largePadding),
                      
                      // Description
                      if (product.description != null && product.description!.isNotEmpty) ...[
                        Text(
                          'Описание',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppConstants.smallPadding),
                        Text(
                          product.description!,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppConstants.largePadding),
                      ],
                      
                      // Reviews Section
                      Text(
                        'Отзывы (${product.countReviews})',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      ReviewList(productId: productId),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Ошибка загрузки: $error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.refresh(productDetailsProvider(productId)),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: productAsync.maybeWhen(
        data: (product) => product.inStock
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: FilledButton(
                    onPressed: () async {
                      final user = ref.read(authStateProvider).user;
                      if (user == null) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Войдите в аккаунт для добавления в корзину'),
                              backgroundColor: AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.small),
                              ),
                            ),
                          );
                        }
                        return;
                      }
                      
                      await ref.read(cartProvider.notifier).addToCart(product.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Добавлено в корзину'),
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.small),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(AppConstants.defaultPadding),
                      child: Text('Добавить в корзину'),
                    ),
                  ),
                ),
              )
            : null,
        orElse: () => null,
      ),
    );
  }
}










