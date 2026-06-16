import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  
  ProductRepositoryImpl(this.remoteDataSource);
  
  @override
  Future<Either<Failure, List<Product>>> getProducts({
    int skip = 0,
    int limit = 20,
    int? sellerId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final products = await remoteDataSource.getProducts(
        skip: skip,
        limit: limit,
        sellerId: sellerId,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      return Right(products.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения товаров: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Product>> getProductById(int productId) async {
    try {
      final product = await remoteDataSource.getProductById(productId);
      return Right(product.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения товара: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Product>> createProduct({
    required int sellerId,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    required int stockQuantity,
  }) async {
    try {
      final product = await remoteDataSource.createProduct(
        sellerId: sellerId,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        stockQuantity: stockQuantity,
      );
      return Right(product.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания товара: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Product>> updateProduct({
    required int productId,
    int? sellerId,
    int? categoryId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (sellerId != null) data['seller_id'] = sellerId;
      if (categoryId != null) data['category_id'] = categoryId;
      if (name != null) data['name'] = name;
      if (description != null) data['description'] = description;
      if (price != null) data['price'] = price;
      if (stockQuantity != null) data['stock_quantity'] = stockQuantity;
      
      final product = await remoteDataSource.updateProduct(
        productId: productId,
        data: data,
      );
      return Right(product.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка обновления товара: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> deleteProduct(int productId) async {
    try {
      await remoteDataSource.deleteProduct(productId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка удаления товара: $e'));
    }
  }
  
  @override
  Future<Either<Failure, List<Category>>> getCategories({
    int skip = 0,
    int limit = 100,
    bool? descSort,
    int? categoryId,
    int? parentId,
    bool? isActive,
  }) async {
    try {
      final categories = await remoteDataSource.getCategories(
        skip: skip,
        limit: limit,
        descSort: descSort,
        categoryId: categoryId,
        parentId: parentId,
        isActive: isActive,
      );
      return Right(categories.map((c) => c.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения категорий: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    int? parentId,
    bool? isActive,
  }) async {
    try {
      final category = await remoteDataSource.createCategory(
        name: name,
        parentId: parentId,
        isActive: isActive,
      );
      return Right(category.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка создания категории: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Category>> updateCategory({
    required int categoryId,
    String? name,
    int? parentId,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (parentId != null) data['parent_id'] = parentId;
      if (isActive != null) data['is_active'] = isActive;
      
      final category = await remoteDataSource.updateCategory(
        categoryId: categoryId,
        data: data,
      );
      return Right(category.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка обновления категории: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> deleteCategory(int categoryId) async {
    try {
      await remoteDataSource.deleteCategory(categoryId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка удаления категории: $e'));
    }
  }
}










