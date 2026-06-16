import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/errors/failures.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

class CreateOrderFromCartUseCase {
  final OrderRepository repository;
  
  CreateOrderFromCartUseCase(this.repository);
  
  Future<Either<Failure, Order>> call({
    required int cartId,
    required int pickupPointId,
    int? customerId,
  }) async {
    return await repository.createOrderFromCart(
      cartId: cartId,
      pickupPointId: pickupPointId,
      customerId: customerId,
    );
  }
}

