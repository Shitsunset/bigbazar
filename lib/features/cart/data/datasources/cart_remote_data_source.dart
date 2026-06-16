import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<CartModel> createCart();
  Future<CartModel> getCart();
  Future<CartModel> addItem({
    required int productId,
    required int quantity,
  });
  Future<CartModel> updateItem({
    required int productId,
    required int quantity,
  });
  Future<void> removeItem(int itemId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final Dio dio;

  CartRemoteDataSourceImpl(this.dio);

  @override
  Future<CartModel> createCart() async {
    try {
      final response = await dio.post(ApiConstants.cart);
      return CartModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }

  @override
  Future<CartModel> getCart() async {
    try {
      final response = await dio.get(ApiConstants.cart);
      return CartModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }

  @override
  Future<CartModel> addItem({
    required int productId,
    required int quantity,
  }) async {
    try {
      await dio.post(
        ApiConstants.cartItems,
        data: {
          'product_id': productId,
          'quantity': quantity,
        },
      );
      return await getCart();
    } on DioException catch (e) {
      throw extractException(e);
    }
  }

  @override
  Future<CartModel> updateItem({
    required int productId,
    required int quantity,
  }) async {
    try {
      await dio.patch(
        ApiConstants.cartItems,
        data: {
          'product_id': productId,
          'quantity': quantity,
        },
      );
      return await getCart();
    } on DioException catch (e) {
      throw extractException(e);
    }
  }

  @override
  Future<void> removeItem(int itemId) async {
    try {
      await dio.delete('${ApiConstants.cartItems}/$itemId');
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}
