import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_data_source.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;
  
  ReviewRepositoryImpl(this.remoteDataSource);
  
  @override
  Future<Either<Failure, List<Review>>> getReviews({
    int skip = 0,
    int limit = 20,
    int? productId,
    int? userId,
  }) async {
    try {
      final reviews = await remoteDataSource.getReviews(
        skip: skip,
        limit: limit,
        productId: productId,
        userId: userId,
      );
      return Right(reviews.map((r) => r.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения отзывов: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Review>> createReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final review = await remoteDataSource.createReview(
        productId: productId,
        userId: userId,
        rating: rating,
        comment: comment,
      );
      return Right(review.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания отзыва: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Review>> updateReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final review = await remoteDataSource.updateReview(
        productId: productId,
        userId: userId,
        rating: rating,
        comment: comment,
      );
      return Right(review.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка обновления отзыва: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> deleteReview({
    required int productId,
    required int userId,
  }) async {
    try {
      await remoteDataSource.deleteReview(
        productId: productId,
        userId: userId,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка удаления отзыва: $e'));
    }
  }
}










