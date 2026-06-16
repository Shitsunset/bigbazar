import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../auth/presentation/providers/session_helpers.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/cart_remote_data_source.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/add_to_cart_usecase.dart';
import '../../domain/usecases/get_cart_usecase.dart';
import '../../domain/usecases/remove_from_cart_usecase.dart';
import '../../domain/usecases/update_cart_item_usecase.dart';

// Data sources
final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>((ref) {
  return CartRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepositoryImpl(ref.watch(cartRemoteDataSourceProvider));
});

// Use cases
final getCartUseCaseProvider = Provider<GetCartUseCase>((ref) {
  return GetCartUseCase(ref.watch(cartRepositoryProvider));
});

final addToCartUseCaseProvider = Provider<AddToCartUseCase>((ref) {
  return AddToCartUseCase(ref.watch(cartRepositoryProvider));
});

final updateCartItemUseCaseProvider = Provider<UpdateCartItemUseCase>((ref) {
  return UpdateCartItemUseCase(ref.watch(cartRepositoryProvider));
});

final removeFromCartUseCaseProvider = Provider<RemoveFromCartUseCase>((ref) {
  return RemoveFromCartUseCase(ref.watch(cartRepositoryProvider));
});

// Cart State
class CartState {
  final Cart? cart;
  final bool isLoading;
  final String? error;

  CartState({
    this.cart,
    this.isLoading = false,
    this.error,
  });

  CartState copyWith({
    Cart? cart,
    bool? isLoading,
    String? error,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final Ref ref;

  CartNotifier(this.ref) : super(CartState());

  Future<void> loadCart() async {
    final userId = await resolveSessionUserId(ref);
    if (userId == null) {
      state = CartState();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    final result = await ref.read(getCartUseCaseProvider).call(userId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (cart) {
        state = CartState(cart: cart, isLoading: false);
      },
    );
  }

  void reset() {
    state = CartState();
  }

  Future<void> addToCart(int productId, {int quantity = 1}) async {
    final userId = await resolveSessionUserId(ref);
    if (userId == null) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await ref.read(addToCartUseCaseProvider).call(
      userId: userId,
      productId: productId,
      quantity: quantity,
    );

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (cart) {
        state = CartState(cart: cart, isLoading: false);
      },
    );
  }

  Future<void> updateQuantity(int itemId, int quantity) async {
    final cart = state.cart;
    final item = cart?.items.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await ref.read(updateCartItemUseCaseProvider).call(
      productId: item.productId,
      quantity: quantity,
    );

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (cart) {
        state = CartState(cart: cart, isLoading: false);
      },
    );
  }

  Future<void> removeItem(int itemId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ref.read(removeFromCartUseCaseProvider).call(itemId);

    await result.fold(
      (failure) async {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (_) async {
        await loadCart();
      },
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final notifier = CartNotifier(ref);

  ref.listen<AuthState>(authStateProvider, (previous, next) {
    if (next.user != null) {
      notifier.loadCart();
    } else if (!next.isLoading && next.user == null) {
      notifier.reset();
    }
  });

  if (ref.read(authStateProvider).user != null) {
    Future.microtask(notifier.loadCart);
  }

  return notifier;
});
