import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/favorites_repository.dart';

class RemoveFavoriteUseCase {
  final FavoritesRepository repository;
  
  RemoveFavoriteUseCase(this.repository);
  
  Future<Either<Failure, String>> call({
    required int userId,
    required int productId,
  }) {
    return repository.removeFavorite(
      userId: userId,
      productId: productId,
    );
  }
}
