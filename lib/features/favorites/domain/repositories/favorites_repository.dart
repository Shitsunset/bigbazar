import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/favorites.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, Favorites>> getFavorites(int userId);
  Future<Either<Failure, String>> toggleFavorite({
    required int userId,
    required int productId,
  });
  Future<Either<Failure, String>> removeFavorite({
    required int userId,
    required int productId,
  });
}
