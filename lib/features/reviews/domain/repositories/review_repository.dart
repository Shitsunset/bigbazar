import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/review.dart';

abstract class ReviewRepository {
  Future<Either<Failure, List<Review>>> getReviews({
    int skip = 0,
    int limit = 20,
    int? productId,
    int? userId,
  });
  
  Future<Either<Failure, Review>> createReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  });
  
  Future<Either<Failure, Review>> updateReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  });
  
  Future<Either<Failure, void>> deleteReview({
    required int productId,
    required int userId,
  });
}










