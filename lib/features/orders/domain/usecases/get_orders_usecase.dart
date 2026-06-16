import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/errors/failures.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

class GetOrdersUseCase {
  final OrderRepository repository;
  
  GetOrdersUseCase(this.repository);
  
  Future<Either<Failure, List<Order>>> call({
    int skip = 0,
    int limit = 20,
    int? customerId,
    int? pickupPointId,
  }) async {
    return await repository.getOrders(
      skip: skip,
      limit: limit,
      customerId: customerId,
      pickupPointId: pickupPointId,
    );
  }
}

