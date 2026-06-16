import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/review_remote_data_source.dart';
import '../../data/repositories/review_repository_impl.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/usecases/get_reviews_usecase.dart';

// Data sources
final reviewRemoteDataSourceProvider = Provider<ReviewRemoteDataSource>((ref) {
  return ReviewRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepositoryImpl(ref.watch(reviewRemoteDataSourceProvider));
});

// Use cases
final getReviewsUseCaseProvider = Provider<GetReviewsUseCase>((ref) {
  return GetReviewsUseCase(ref.watch(reviewRepositoryProvider));
});

// Reviews provider
final reviewsProvider = FutureProvider.family<List<Review>, int>((ref, productId) async {
  final result = await ref.read(getReviewsUseCaseProvider).call(
    productId: productId,
  );
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (reviews) => reviews,
  );
});










