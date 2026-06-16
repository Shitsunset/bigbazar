import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../routing/home_tab_provider.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../providers/product_providers.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banners.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  final bool showBanner;
  
  const ProductsScreen({
    super.key,
    this.showBanner = true, // По умолчанию показываем баннер на главной
  });
  
  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  int? _selectedCategoryId;
  String _sortBy = 'popular';
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Загружаем товары при первом открытии
    Future.microtask(() {
      ref.read(productsProvider.notifier).loadProducts(refresh: true);
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(productsProvider.notifier).loadMore();
    }
  }
  
  void _onCategorySelected(int? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
    ref.read(productsProvider.notifier).setCategory(categoryId);
  }
  
  Future<void> _addToCart(int productId) async {
    final user = ref.read(authStateProvider).user;
    if (user == null) {
      // Показываем диалог с предложением войти
      _showLoginDialog(context);
      return;
    }
    
    await ref.read(cartProvider.notifier).addToCart(productId);
    
    // Принудительно перезагружаем корзину
    await ref.read(cartProvider.notifier).loadCart();
    
    if (mounted) {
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
  
  void _showLoginDialog(BuildContext context, {String message = 'Чтобы добавлять товары в корзину, необходимо войти в аккаунт'}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        title: const Text(
          'Требуется авторизация',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            child: const Text('Войти'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _toggleFavorite(int productId) async {
    final user = ref.read(authStateProvider).user;
    if (user == null) {
      _showLoginDialog(context, message: 'Чтобы добавлять товары в избранное, необходимо войти в аккаунт');
      return;
    }
    
    await ref.read(favoritesProvider.notifier).toggleFavorite(productId);
  }
  
  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final categoriesState = ref.watch(categoriesProvider);
    final cartState = ref.watch(cartProvider);
    final favoritesState = ref.watch(favoritesProvider);
    final cartItemsCount = cartState.cart?.items.length ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Шапка с логотипом и поиском
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // Логотип и иконки
                  Row(
                    children: [
                      // Логотип BigBazar (белый)
                      _buildLogo(),
                      const Spacer(),
                      // Иконки справа
                      IconButton(
                        icon: const Icon(
                          Icons.favorite_border,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () {
                          ref.read(homeTabIndexProvider.notifier).setTab(HomeTabNotifier.favorites);
                        },
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              ref.read(homeTabIndexProvider.notifier).setTab(HomeTabNotifier.cart);
                            },
                          ),
                          if (cartItemsCount > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  cartItemsCount > 99 ? '99+' : cartItemsCount.toString(),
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
                      IconButton(
                        icon: const Icon(
                          Icons.person_outline,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () {
                          ref.read(homeTabIndexProvider.notifier).setTab(HomeTabNotifier.profile);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Поисковая строка - закругленная как в WB
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText: 'Поиск товаров...',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.grey,
                          size: 22,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                      onSubmitted: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Категории (горизонтальный скролл)
                  SizedBox(
                    height: 36,
                    child: categoriesState.when(
                      data: (categories) => ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _buildCategoryChip(
                              label: 'Все',
                              isSelected: _selectedCategoryId == null,
                              onTap: () => _onCategorySelected(null),
                            );
                          }
                          
                          final category = categories[index - 1];
                          return _buildCategoryChip(
                            label: category.name,
                            isSelected: _selectedCategoryId == category.id,
                            onTap: () => _onCategorySelected(category.id),
                          );
                        },
                      ),
                      loading: () => const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      error: (_, __) => const SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
            
            // Сетка товаров с баннером и фильтрами внутри скролла
            Expanded(
              child: _buildProductsWithBanner(productsState, favoritesState),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProductsWithBanner(ProductsState state, FavoritesState favoritesState) {
    // Фильтруем товары по поисковому запросу
    final filteredProducts = _searchQuery.isEmpty
        ? state.products
        : state.products.where((product) {
            return product.name.toLowerCase().contains(_searchQuery) ||
                   (product.description?.toLowerCase().contains(_searchQuery) ?? false);
          }).toList();
    
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(productsProvider.notifier).refresh();
      },
      color: const Color(0xFF6B1EFF),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
        // Баннеры распродажи - показываем только на главной вкладке
        if (widget.showBanner)
          const SliverToBoxAdapter(
            child: PromoBanners(),
          ),
        
        // Фильтры и сортировка
        SliverToBoxAdapter(
          child: Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                _buildFilterButton(
                  icon: Icons.tune,
                  label: 'Фильтры',
                  onTap: () => _showFiltersBottomSheet(context),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  icon: Icons.sort,
                  label: _sortLabel,
                  onTap: () => _showSortBottomSheet(context),
                ),
                const Spacer(),
                Text(
                  '${filteredProducts.length} товаров',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Состояния загрузки/ошибки/пустоты
        if (state.isLoading && state.products.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.52,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildSkeletonCard(),
                childCount: 6,
              ),
            ),
          )
        else if (state.error != null && state.products.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Ошибка загрузки',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.error ?? 'Не удалось загрузить товары',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.darkTextSecondary 
                            : AppColors.lightTextSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(productsProvider.notifier).refresh();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (state.products.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 80,
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.darkTextSecondary 
                          : Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Товары не найдены',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Попробуйте изменить фильтры',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.darkTextSecondary 
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (_searchQuery.isNotEmpty && filteredProducts.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.darkTextSecondary 
                          : Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Ничего не найдено',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Попробуйте изменить запрос',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.darkTextSecondary 
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          // Сетка товаров
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.52,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= filteredProducts.length) {
                    return _buildSkeletonCard();
                  }
                  
                  final product = filteredProducts[index];
                  return ProductCard(
                    product: product,
                    onAddToCart: () => _addToCart(product.id),
                    onFavorite: () => _toggleFavorite(product.id),
                    isFavorite: favoritesState.isFavorite(product.id),
                    isFavoriteLoading: favoritesState.isProductLoading(product.id),
                  );
                },
                childCount: filteredProducts.length + (state.isLoading && _searchQuery.isEmpty ? 2 : 0),
              ),
            ),
          ),
      ],
      ),
    );
  }
  
  String get _sortLabel {
    switch (_sortBy) {
      case 'price_asc':
        return 'По цене ↑';
      case 'price_desc':
        return 'По цене ↓';
      case 'rating':
        return 'По рейтингу';
      case 'new':
        return 'Новинки';
      default:
        return 'Популярные';
    }
  }
  
  Widget _buildCategoryChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected 
                ? const Color(0xFF6B1EFF) 
                : (isDark ? Colors.grey[800] : Colors.white),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected 
                  ? const Color(0xFF6B1EFF) 
                  : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected 
                  ? Colors.white 
                  : (isDark ? Colors.grey[200] : Colors.grey[800]),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildFilterButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSkeletonCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[200],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: 80,
                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 12,
                    width: 100,
                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showFiltersBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Фильтры',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Сбросить фильтры
                    },
                    child: const Text('Сбросить'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Цена',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'От',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'До',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B1EFF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Применить',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Сортировка',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            _buildSortOption('popular', 'Популярные'),
            _buildSortOption('new', 'Новинки'),
            _buildSortOption('price_asc', 'Сначала дешевые'),
            _buildSortOption('price_desc', 'Сначала дорогие'),
            _buildSortOption('rating', 'По рейтингу'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSortOption(String value, String label) {
    final isSelected = _sortBy == value;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF6B1EFF) : null,
          fontWeight: isSelected ? FontWeight.w600 : null,
        ),
      ),
      trailing: isSelected 
          ? const Icon(Icons.check, color: Color(0xFF6B1EFF))
          : null,
      onTap: () {
        setState(() {
          _sortBy = value;
        });
        Navigator.pop(context);
      },
    );
  }
  
  // Логотип BigBazar
  Widget _buildLogo() {
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(
        Colors.white,
        BlendMode.srcIn,
      ),
      child: Image.asset(
        'assets/images/logo_horizontal_black.png',
        height: 40,
        fit: BoxFit.contain,
      ),
    );
  }
}
