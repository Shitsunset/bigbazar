import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/errors/failures.dart';
import '../entities/order.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<Order>>> getOrders({
    int skip = 0,
    int limit = 20,
    int? customerId,
    int? pickupPointId,
  });
  
  Future<Either<Failure, Order>> createOrder({
    required int productId,
    required int quantity,
    required int customerId,
    required int pickupPointId,
  });
  
  Future<Either<Failure, Order>> createOrderFromCart({
    required int cartId,
    required int pickupPointId,
    int? customerId,
  });
  
  Future<Either<Failure, Order>> updateOrder({
    required int orderId,
    int? statusId,
    int? pickupPointId,
  });
}

