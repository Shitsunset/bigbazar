import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/favorites_repository.dart';

class ToggleFavoriteUseCase {
  final FavoritesRepository repository;
  
  ToggleFavoriteUseCase(this.repository);
  
  Future<Either<Failure, String>> call({
    required int userId,
    required int productId,
  }) {
    return repository.toggleFavorite(
      userId: userId,
      productId: productId,
    );
  }
}
