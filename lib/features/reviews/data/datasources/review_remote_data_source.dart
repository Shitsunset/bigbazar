import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/review_model.dart';

abstract class ReviewRemoteDataSource {
  Future<List<ReviewModel>> getReviews({
    int skip = 0,
    int limit = 20,
    int? productId,
    int? userId,
  });
  
  Future<ReviewModel> createReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  });
  
  Future<ReviewModel> updateReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  });
  
  Future<void> deleteReview({
    required int productId,
    required int userId,
  });
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final Dio dio;
  
  ReviewRemoteDataSourceImpl(this.dio);
  
  @override
  Future<List<ReviewModel>> getReviews({
    int skip = 0,
    int limit = 20,
    int? productId,
    int? userId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (productId != null) queryParams['product_id'] = productId;
      if (userId != null) queryParams['user_id'] = userId;
      
      final response = await dio.get(
        ApiConstants.reviews,
        queryParameters: queryParams,
      );
      
      if (response.data is! List) {
        print('ERROR: Reviews response is not a list: ${response.data}');
        return [];
      }
      
      final List<dynamic> data = response.data;
      final reviews = <ReviewModel>[];
      
      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            reviews.add(ReviewModel.fromJson(json));
          }
        } catch (e) {
          print('ERROR parsing review: $e, data: $json');
        }
      }
      
      return reviews;
    } on DioException catch (e) {
      throw extractException(e);
    } catch (e) {
      print('ERROR getReviews: $e');
      rethrow;
    }
  }
  
  @override
  Future<ReviewModel> createReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.reviews,
        data: {
          'product_id': productId,
          'user_id': userId,
          'rating': rating,
          if (comment != null) 'comment': comment,
        },
      );
      
      return ReviewModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<ReviewModel> updateReview({
    required int productId,
    required int userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.reviews}/products/$productId/users/$userId',
        data: {
          'rating': rating,
          if (comment != null) 'comment': comment,
        },
      );
      
      return ReviewModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<void> deleteReview({
    required int productId,
    required int userId,
  }) async {
    try {
      await dio.delete('${ApiConstants.reviews}/products/$productId/users/$userId');
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}

