import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

class GetReviewsUseCase {
  final ReviewRepository repository;
  
  GetReviewsUseCase(this.repository);
  
  Future<Either<Failure, List<Review>>> call({
    int skip = 0,
    int limit = 20,
    int? productId,
    int? userId,
  }) async {
    return await repository.getReviews(
      skip: skip,
      limit: limit,
      productId: productId,
      userId: userId,
    );
  }
}










