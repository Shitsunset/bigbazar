import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders({
    int skip = 0,
    int limit = 20,
    int? customerId,
    int? pickupPointId,
  });
  
  Future<OrderModel> createOrder({
    required int productId,
    required int quantity,
    required int customerId,
    required int pickupPointId,
  });
  
  Future<OrderModel> createOrderFromCart({
    required int cartId,
    required int pickupPointId,
  });
  
  Future<OrderModel> updateOrder({
    required int orderId,
    Map<String, dynamic>? data,
  });
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio dio;
  
  OrderRemoteDataSourceImpl(this.dio);
  
  @override
  Future<List<OrderModel>> getOrders({
    int skip = 0,
    int limit = 20,
    int? customerId,
    int? pickupPointId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (customerId != null) queryParams['customer_id'] = customerId;
      if (pickupPointId != null) queryParams['pickup_point_id'] = pickupPointId;
      
      final response = await dio.get(
        ApiConstants.orders,
        queryParameters: queryParams,
      );
      
      if (response.data is! List) {
        print('ERROR: Orders response is not a list: ${response.data}');
        return [];
      }
      
      final List<dynamic> data = response.data;
      final orders = <OrderModel>[];
      
      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            orders.add(OrderModel.fromJson(json));
          }
        } catch (e) {
          print('ERROR parsing order: $e, data: $json');
        }
      }
      
      return orders;
    } on DioException catch (e) {
      throw extractException(e);
    } catch (e) {
      print('ERROR getOrders: $e');
      rethrow;
    }
  }
  
  @override
  Future<OrderModel> createOrder({
    required int productId,
    required int quantity,
    required int customerId,
    required int pickupPointId,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.orders,
        data: {
          'product_id': productId,
          'quantity': quantity,
          'customer_id': customerId,
          'pickup_point_id': pickupPointId,
        },
      );
      
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<OrderModel> createOrderFromCart({
    required int cartId,
    required int pickupPointId,
  }) async {
    try {
      // POST /v1/orders/{cart_id}?pickup_point_id={id}
      // orders endpoint уже имеет trailing slash, убираем его для этого запроса
      final ordersPath = ApiConstants.orders.endsWith('/') 
          ? ApiConstants.orders.substring(0, ApiConstants.orders.length - 1)
          : ApiConstants.orders;
      
      // API требует body, даже если это пустой объект
      final response = await dio.post(
        '$ordersPath/$cartId?pickup_point_id=$pickupPointId',
        data: {}, // Пустое тело запроса
      );
      
      if (response.data == null) {
        throw ServerException('Пустой ответ от сервера', statusCode: response.statusCode);
      }
      
      if (response.data is! Map<String, dynamic>) {
        throw ServerException('Неверный формат ответа от сервера', statusCode: response.statusCode);
      }
      
      final responseData = response.data as Map<String, dynamic>;
      
      // Логируем ответ для отладки
      if (kDebugMode) {
        debugPrint('Create order response: $responseData');
      }
      
      return OrderModel.fromJson(responseData);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<OrderModel> updateOrder({
    required int orderId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.orders}/$orderId',
        data: data,
      );
      
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}

