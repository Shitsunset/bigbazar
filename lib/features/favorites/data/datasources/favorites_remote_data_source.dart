import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/favorites_model.dart';

abstract class FavoritesRemoteDataSource {
  Future<FavoritesModel> getFavorites();

  Future<void> toggleFavorite({required int productId});

  Future<void> removeFavorite({required int productId});
}

class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  final Dio dio;

  FavoritesRemoteDataSourceImpl(this.dio);

  @override
  Future<FavoritesModel> getFavorites() async {
    try {
      if (kDebugMode) {
        debugPrint('📡 GET ${ApiConstants.favorites}');
      }
      final response = await dio.get(ApiConstants.favorites);
      if (kDebugMode) {
        debugPrint('📡 Response: ${response.data}');
      }
      return FavoritesModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('📡 Error getFavorites: $e');
      }
      throw extractException(e);
    }
  }

  @override
  Future<void> toggleFavorite({required int productId}) async {
    try {
      if (kDebugMode) {
        debugPrint('📡 POST ${ApiConstants.favoriteItems} productId=$productId');
      }
      await dio.post(
        ApiConstants.favoriteItems,
        data: {'product_id': productId},
      );
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('📡 Error toggleFavorite: $e');
      }
      throw extractException(e);
    }
  }

  @override
  Future<void> removeFavorite({required int productId}) async {
    try {
      if (kDebugMode) {
        debugPrint('📡 DELETE ${ApiConstants.favoriteItems}/$productId');
      }
      await dio.delete('${ApiConstants.favoriteItems}/$productId');
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('📡 Error removeFavorite: $e');
      }
      throw extractException(e);
    }
  }
}
