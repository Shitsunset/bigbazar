import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;

  CartRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, Cart>> createCart(int userId) async {
    try {
      final cart = await remoteDataSource.createCart();
      return Right(cart.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания корзины: $e'));
    }
  }

  @override
  Future<Either<Failure, Cart>> getCart(int userId) async {
    try {
      final cart = await remoteDataSource.getCart();
      return Right(cart.toEntity());
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return await createCart(userId);
      }
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения корзины: $e'));
    }
  }

  @override
  Future<Either<Failure, Cart>> addItem({
    required int userId,
    required int productId,
    required int quantity,
  }) async {
    try {
      final cart = await remoteDataSource.addItem(
        productId: productId,
        quantity: quantity,
      );
      return Right(cart.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка добавления товара: $e'));
    }
  }

  @override
  Future<Either<Failure, Cart>> updateItem({
    required int productId,
    required int quantity,
  }) async {
    try {
      final cart = await remoteDataSource.updateItem(
        productId: productId,
        quantity: quantity,
      );
      return Right(cart.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка обновления товара: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removeItem(int itemId) async {
    try {
      await remoteDataSource.removeItem(itemId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка удаления товара: $e'));
    }
  }
}
