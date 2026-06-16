import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;
  
  OrderRepositoryImpl(this.remoteDataSource);
  
  @override
  Future<Either<Failure, List<Order>>> getOrders({
    int skip = 0,
    int limit = 20,
    int? customerId,
    int? pickupPointId,
  }) async {
    try {
      final orders = await remoteDataSource.getOrders(
        skip: skip,
        limit: limit,
        customerId: customerId,
        pickupPointId: pickupPointId,
      );
      return Right(orders.map((o) => o.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения заказов: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Order>> createOrder({
    required int productId,
    required int quantity,
    required int customerId,
    required int pickupPointId,
  }) async {
    try {
      final order = await remoteDataSource.createOrder(
        productId: productId,
        quantity: quantity,
        customerId: customerId,
        pickupPointId: pickupPointId,
      );
      return Right(order.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания заказа: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Order>> createOrderFromCart({
    required int cartId,
    required int pickupPointId,
    int? customerId,
  }) async {
    try {
      final order = await remoteDataSource.createOrderFromCart(
        cartId: cartId,
        pickupPointId: pickupPointId,
      );
      return Right(order.toEntity(fallbackCustomerId: customerId));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on Exception catch (e) {
      return Left(ServerFailure('Ошибка создания заказа: ${e.toString()}'));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания заказа: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Order>> updateOrder({
    required int orderId,
    int? statusId,
    int? pickupPointId,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (statusId != null) data['status_id'] = statusId;
      if (pickupPointId != null) data['pickup_point_id'] = pickupPointId;
      
      final order = await remoteDataSource.updateOrder(
        orderId: orderId,
        data: data,
      );
      return Right(order.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка обновления заказа: $e'));
    }
  }
}

