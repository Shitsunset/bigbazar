import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../auth/presentation/providers/session_helpers.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/favorites_remote_data_source.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../domain/entities/favorites.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/usecases/get_favorites_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/remove_favorite_usecase.dart';

// Data sources
final favoritesRemoteDataSourceProvider = Provider<FavoritesRemoteDataSource>((ref) {
  return FavoritesRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepositoryImpl(ref.watch(favoritesRemoteDataSourceProvider));
});

// Use cases
final getFavoritesUseCaseProvider = Provider<GetFavoritesUseCase>((ref) {
  return GetFavoritesUseCase(ref.watch(favoritesRepositoryProvider));
});

final toggleFavoriteUseCaseProvider = Provider<ToggleFavoriteUseCase>((ref) {
  return ToggleFavoriteUseCase(ref.watch(favoritesRepositoryProvider));
});

final removeFavoriteUseCaseProvider = Provider<RemoveFavoriteUseCase>((ref) {
  return RemoveFavoriteUseCase(ref.watch(favoritesRepositoryProvider));
});

// Favorites State
class FavoritesState {
  final Favorites? favorites;
  final bool isLoading;
  final String? error;
  final Set<int> loadingProductIds;

  FavoritesState({
    this.favorites,
    this.isLoading = false,
    this.error,
    this.loadingProductIds = const {},
  });

  FavoritesState copyWith({
    Favorites? favorites,
    bool? isLoading,
    String? error,
    Set<int>? loadingProductIds,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      loadingProductIds: loadingProductIds ?? this.loadingProductIds,
    );
  }

  bool isFavorite(int productId) {
    return favorites?.containsProduct(productId) ?? false;
  }

  bool isProductLoading(int productId) {
    return loadingProductIds.contains(productId);
  }
}

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final Ref ref;

  FavoritesNotifier(this.ref) : super(FavoritesState());

  Future<void> loadFavorites() async {
    if (kDebugMode) {
      debugPrint('📥 loadFavorites called');
    }

    final userId = await resolveSessionUserId(ref);
    if (userId == null) {
      if (kDebugMode) {
        debugPrint('❌ loadFavorites: userId is null');
      }
      state = FavoritesState();
      return;
    }

    if (kDebugMode) {
      debugPrint('👤 loadFavorites: userId = $userId');
    }

    state = state.copyWith(isLoading: true, error: null);

    final result = await ref.read(getFavoritesUseCaseProvider).call(userId);

    result.fold(
      (failure) {
        if (kDebugMode) {
          debugPrint('❌ loadFavorites error: ${failure.message}');
        }
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (favorites) {
        if (kDebugMode) {
          debugPrint('✅ loadFavorites success: ${favorites.items.length} items');
        }
        state = FavoritesState(favorites: favorites, isLoading: false);
      },
    );
  }

  void reset() {
    state = FavoritesState();
  }

  Future<void> toggleFavorite(int productId) async {
    if (kDebugMode) {
      debugPrint('🔄 toggleFavorite called for productId: $productId');
    }

    final userId = await resolveSessionUserId(ref);
    if (userId == null) {
      if (kDebugMode) {
        debugPrint('❌ toggleFavorite: userId is null');
      }
      return;
    }

    state = state.copyWith(
      loadingProductIds: {...state.loadingProductIds, productId},
    );

    final result = await ref.read(toggleFavoriteUseCaseProvider).call(
      userId: userId,
      productId: productId,
    );

    await result.fold(
      (failure) async {
        if (kDebugMode) {
          debugPrint('❌ toggleFavorite error: ${failure.message}');
        }
        state = state.copyWith(
          error: failure.message,
          loadingProductIds:
              state.loadingProductIds.where((id) => id != productId).toSet(),
        );
      },
      (response) async {
        if (kDebugMode) {
          debugPrint('✅ toggleFavorite success: $response');
        }
        await loadFavorites();
        state = state.copyWith(
          loadingProductIds:
              state.loadingProductIds.where((id) => id != productId).toSet(),
        );
      },
    );
  }

  Future<void> removeFavorite(int productId) async {
    final userId = await resolveSessionUserId(ref);
    if (userId == null) return;

    state = state.copyWith(
      loadingProductIds: {...state.loadingProductIds, productId},
    );

    final result = await ref.read(removeFavoriteUseCaseProvider).call(
      userId: userId,
      productId: productId,
    );

    await result.fold(
      (failure) async {
        state = state.copyWith(
          error: failure.message,
          loadingProductIds:
              state.loadingProductIds.where((id) => id != productId).toSet(),
        );
      },
      (_) async {
        await loadFavorites();
        state = state.copyWith(
          loadingProductIds:
              state.loadingProductIds.where((id) => id != productId).toSet(),
        );
      },
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  final notifier = FavoritesNotifier(ref);

  ref.listen<AuthState>(authStateProvider, (previous, next) {
    if (next.user != null) {
      notifier.loadFavorites();
    } else if (!next.isLoading && next.user == null) {
      notifier.reset();
    }
  });

  if (ref.read(authStateProvider).user != null) {
    Future.microtask(notifier.loadFavorites);
  }

  return notifier;
});
