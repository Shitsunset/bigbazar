import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({
    int skip = 0,
    int limit = 20,
    int? sellerId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  });
  
  Future<Either<Failure, Product>> getProductById(int productId);
  
  Future<Either<Failure, Product>> createProduct({
    required int sellerId,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    required int stockQuantity,
  });
  
  Future<Either<Failure, Product>> updateProduct({
    required int productId,
    int? sellerId,
    int? categoryId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
  });
  
  Future<Either<Failure, void>> deleteProduct(int productId);
  
  Future<Either<Failure, List<Category>>> getCategories({
    int skip = 0,
    int limit = 100,
    bool? descSort,
    int? categoryId,
    int? parentId,
    bool? isActive,
  });
  
  Future<Either<Failure, Category>> createCategory({
    required String name,
    int? parentId,
    bool? isActive,
  });
  
  Future<Either<Failure, Category>> updateCategory({
    required int categoryId,
    String? name,
    int? parentId,
    bool? isActive,
  });
  
  Future<Either<Failure, void>> deleteCategory(int categoryId);
}










