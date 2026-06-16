import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/pickup_point_model.dart';

abstract class PickupPointRemoteDataSource {
  Future<List<PickupPointModel>> getPickupPoints({
    int skip = 0,
    int limit = 100,
    String? city,
    bool? isActive,
  });
  
  Future<PickupPointModel> getPickupPointById(int pickupPointId);
  
  Future<List<PickupPointModel>> getUserPickupPoints(int userId);
}

class PickupPointRemoteDataSourceImpl implements PickupPointRemoteDataSource {
  final Dio dio;
  
  PickupPointRemoteDataSourceImpl(this.dio);
  
  @override
  Future<List<PickupPointModel>> getPickupPoints({
    int skip = 0,
    int limit = 100,
    String? city,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (city != null) queryParams['city'] = city;
      if (isActive != null) queryParams['is_active'] = isActive;
      
      final response = await dio.get(
        ApiConstants.pickupPoints,
        queryParameters: queryParams,
      );
      
      if (response.data is! List) {
        print('ERROR: PickupPoints response is not a list: ${response.data}');
        return [];
      }
      
      final List<dynamic> data = response.data;
      final pickupPoints = <PickupPointModel>[];
      
      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            pickupPoints.add(PickupPointModel.fromJson(json));
          }
        } catch (e) {
          print('ERROR parsing pickup point: $e, data: $json');
        }
      }
      
      return pickupPoints;
    } on DioException catch (e) {
      throw extractException(e);
    } catch (e) {
      print('ERROR getPickupPoints: $e');
      rethrow;
    }
  }
  
  @override
  Future<PickupPointModel> getPickupPointById(int pickupPointId) async {
    try {
      final response = await dio.get('${ApiConstants.pickupPoints}/$pickupPointId');
      return PickupPointModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<List<PickupPointModel>> getUserPickupPoints(int userId) async {
    try {
      final response = await dio.get('${ApiConstants.pickupPoints}/user/$userId');
      final List<dynamic> data = response.data;
      return data.map((json) => PickupPointModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}

