import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/get_product_details_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';

// Data sources
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((ref) {
  return ProductRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(ref.watch(productRemoteDataSourceProvider));
});

// Use cases
final getProductsUseCaseProvider = Provider<GetProductsUseCase>((ref) {
  return GetProductsUseCase(ref.watch(productRepositoryProvider));
});

final getProductDetailsUseCaseProvider = Provider<GetProductDetailsUseCase>((ref) {
  return GetProductDetailsUseCase(ref.watch(productRepositoryProvider));
});

final getCategoriesUseCaseProvider = Provider<GetCategoriesUseCase>((ref) {
  return GetCategoriesUseCase(ref.watch(productRepositoryProvider));
});

// State providers
class ProductsState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int skip;
  
  ProductsState({
    this.products = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.skip = 0,
  });
  
  ProductsState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? skip,
  }) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      skip: skip ?? this.skip,
    );
  }
}

class ProductsNotifier extends StateNotifier<ProductsState> {
  final Ref ref;
  int? _categoryId;
  double? _minPrice;
  double? _maxPrice;
  
  ProductsNotifier(this.ref) : super(ProductsState());
  
  Future<void> loadProducts({
    int? categoryId,
    double? minPrice,
    double? maxPrice,
    bool refresh = false,
  }) async {
    if (refresh) {
      state = ProductsState(isLoading: true);
      _categoryId = categoryId;
      _minPrice = minPrice;
      _maxPrice = maxPrice;
    } else {
      if (state.isLoading || !state.hasMore) return;
      state = state.copyWith(isLoading: true);
    }
    
    final result = await ref.read(getProductsUseCaseProvider).call(
      skip: refresh ? 0 : state.skip,
      limit: 20,
      categoryId: categoryId ?? _categoryId,
      minPrice: minPrice ?? _minPrice,
      maxPrice: maxPrice ?? _maxPrice,
    );
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (products) {
        if (refresh) {
          state = ProductsState(
            products: products,
            isLoading: false,
            hasMore: products.length >= 20,
            skip: products.length,
          );
        } else {
          state = state.copyWith(
            products: [...state.products, ...products],
            isLoading: false,
            hasMore: products.length >= 20,
            skip: state.skip + products.length,
          );
        }
      },
    );
  }
  
  Future<void> refresh() async {
    await loadProducts(refresh: true);
  }
  
  Future<void> loadMore() async {
    await loadProducts();
  }
  
  Future<void> setCategory(int? categoryId) async {
    _categoryId = categoryId;
    await loadProducts(categoryId: categoryId, refresh: true);
  }
  
  void clearError() {
    state = state.copyWith(error: null);
  }
}

final productsProvider = StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
  return ProductsNotifier(ref);
});

// Product details provider
final productDetailsProvider = FutureProvider.family<Product, int>((ref, productId) async {
  final result = await ref.read(getProductDetailsUseCaseProvider).call(productId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (product) => product,
  );
});

// Categories provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final result = await ref.read(getCategoriesUseCaseProvider).call(
    isActive: true,
  );
  return result.fold(
    (failure) => throw Exception(failure.message),
    (categories) => categories,
  );
});

