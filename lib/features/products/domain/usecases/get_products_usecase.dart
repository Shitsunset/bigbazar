import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository repository;
  
  GetProductsUseCase(this.repository);
  
  Future<Either<Failure, List<Product>>> call({
    int skip = 0,
    int limit = 20,
    int? sellerId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  }) async {
    return await repository.getProducts(
      skip: skip,
      limit: limit,
      sellerId: sellerId,
      categoryId: categoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  }
}










