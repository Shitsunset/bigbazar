import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart.dart';
import '../repositories/cart_repository.dart';

class UpdateCartItemUseCase {
  final CartRepository repository;

  UpdateCartItemUseCase(this.repository);

  Future<Either<Failure, Cart>> call({
    required int productId,
    required int quantity,
  }) async {
    return await repository.updateItem(
      productId: productId,
      quantity: quantity,
    );
  }
}
