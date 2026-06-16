import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart.dart';
import '../repositories/cart_repository.dart';

class AddToCartUseCase {
  final CartRepository repository;
  
  AddToCartUseCase(this.repository);
  
  Future<Either<Failure, Cart>> call({
    required int userId,
    required int productId,
    int quantity = 1,
  }) async {
    return await repository.addItem(
      userId: userId,
      productId: productId,
      quantity: quantity,
    );
  }
}










