import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/favorites.dart';
import '../repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  final FavoritesRepository repository;
  
  GetFavoritesUseCase(this.repository);
  
  Future<Either<Failure, Favorites>> call(int userId) {
    return repository.getFavorites(userId);
  }
}
