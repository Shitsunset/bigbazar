import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/cart_repository.dart';

class RemoveFromCartUseCase {
  final CartRepository repository;
  
  RemoveFromCartUseCase(this.repository);
  
  Future<Either<Failure, void>> call(int itemId) async {
    return await repository.removeItem(itemId);
  }
}










