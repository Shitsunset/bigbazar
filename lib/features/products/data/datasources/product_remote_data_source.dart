import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({
    int skip = 0,
    int limit = 20,
    int? sellerId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  });
  
  Future<ProductModel> getProductById(int productId);
  
  Future<ProductModel> createProduct({
    required int sellerId,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    required int stockQuantity,
  });
  
  Future<ProductModel> updateProduct({
    required int productId,
    Map<String, dynamic>? data,
  });
  
  Future<void> deleteProduct(int productId);
  
  Future<List<CategoryModel>> getCategories({
    int skip = 0,
    int limit = 100,
    bool? descSort,
    int? categoryId,
    int? parentId,
    bool? isActive,
  });
  
  Future<CategoryModel> createCategory({
    required String name,
    int? parentId,
    bool? isActive,
  });
  
  Future<CategoryModel> updateCategory({
    required int categoryId,
    Map<String, dynamic>? data,
  });
  
  Future<void> deleteCategory(int categoryId);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;
  
  ProductRemoteDataSourceImpl(this.dio);
  
  @override
  Future<List<ProductModel>> getProducts({
    int skip = 0,
    int limit = 20,
    int? sellerId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (sellerId != null) queryParams['seller_id'] = sellerId;
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (minPrice != null) queryParams['min_price'] = minPrice;
      if (maxPrice != null) queryParams['max_price'] = maxPrice;
      
      final response = await dio.get(
        ApiConstants.products,
        queryParameters: queryParams,
      );
      
      if (response.data is! List) {
        print('ERROR: Products response is not a list: ${response.data}');
        return [];
      }
      
      final List<dynamic> data = response.data;
      final products = <ProductModel>[];
      
      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            products.add(ProductModel.fromJson(json));
          }
        } catch (e) {
          print('ERROR parsing product: $e, data: $json');
        }
      }
      
      return products;
    } catch (e) {
      print('ERROR getProducts: $e');
      rethrow;
    }
  }
  
  @override
  Future<ProductModel> getProductById(int productId) async {
    final response = await dio.get('${ApiConstants.products}/$productId');
    return ProductModel.fromJson(response.data);
  }
  
  @override
  Future<ProductModel> createProduct({
    required int sellerId,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    required int stockQuantity,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.products,
        data: {
          'seller_id': sellerId,
          'category_id': categoryId,
          'name': name,
          'description': description,
          'price': price,
          'stock_quantity': stockQuantity,
        },
      );
      
      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<ProductModel> updateProduct({
    required int productId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.products}/$productId',
        data: data,
      );
      
      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<void> deleteProduct(int productId) async {
    try {
      await dio.delete('${ApiConstants.products}/$productId');
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<List<CategoryModel>> getCategories({
    int skip = 0,
    int limit = 100,
    bool? descSort,
    int? categoryId,
    int? parentId,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (descSort != null) queryParams['desc_sort'] = descSort;
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (parentId != null) queryParams['parent_id'] = parentId;
      if (isActive != null) queryParams['is_active'] = isActive;
      
      final response = await dio.get(
        ApiConstants.categories,
        queryParameters: queryParams,
      );
      
      if (response.data is! List) {
        print('ERROR: Categories response is not a list: ${response.data}');
        return [];
      }
      
      final List<dynamic> data = response.data;
      final categories = <CategoryModel>[];
      
      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            categories.add(CategoryModel.fromJson(json));
          }
        } catch (e) {
          print('ERROR parsing category: $e, data: $json');
        }
      }
      
      return categories;
    } on DioException catch (e) {
      throw extractException(e);
    } catch (e) {
      print('ERROR getCategories: $e');
      rethrow;
    }
  }
  
  @override
  Future<CategoryModel> createCategory({
    required String name,
    int? parentId,
    bool? isActive,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.categories,
        data: {
          'name': name,
          if (parentId != null) 'parent_id': parentId,
          if (isActive != null) 'is_active': isActive,
        },
      );
      
      return CategoryModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<CategoryModel> updateCategory({
    required int categoryId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.categories}/$categoryId',
        data: data,
      );
      
      return CategoryModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<void> deleteCategory(int categoryId) async {
    try {
      await dio.delete('${ApiConstants.categories}/$categoryId');
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}

