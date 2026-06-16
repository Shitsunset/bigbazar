import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart.dart';

abstract class CartRepository {
  Future<Either<Failure, Cart>> createCart(int userId);
  
  Future<Either<Failure, Cart>> getCart(int userId);
  
  Future<Either<Failure, Cart>> addItem({
    required int userId,
    required int productId,
    required int quantity,
  });
  
  Future<Either<Failure, Cart>> updateItem({
    required int productId,
    required int quantity,
  });
  
  Future<Either<Failure, void>> removeItem(int itemId);
}
