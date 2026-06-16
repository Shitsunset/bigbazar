import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../auth/presentation/providers/session_helpers.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/order_remote_data_source.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/usecases/create_order_from_cart_usecase.dart';
import '../../domain/usecases/get_orders_usecase.dart';

// Data sources
final orderRemoteDataSourceProvider = Provider<OrderRemoteDataSource>((ref) {
  return OrderRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(ref.watch(orderRemoteDataSourceProvider));
});

// Use cases
final getOrdersUseCaseProvider = Provider<GetOrdersUseCase>((ref) {
  return GetOrdersUseCase(ref.watch(orderRepositoryProvider));
});

final createOrderFromCartUseCaseProvider = Provider<CreateOrderFromCartUseCase>((ref) {
  return CreateOrderFromCartUseCase(ref.watch(orderRepositoryProvider));
});

// Orders state
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  ref.watch(authStateProvider);
  final userId = await resolveSessionUserId(ref);

  if (userId == null) {
    throw Exception('Пользователь не авторизован');
  }
  
  final result = await ref.read(getOrdersUseCaseProvider).call(customerId: userId);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (orders) => orders,
  );
});










