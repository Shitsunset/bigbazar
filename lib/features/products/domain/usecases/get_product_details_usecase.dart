import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetailsUseCase {
  final ProductRepository repository;
  
  GetProductDetailsUseCase(this.repository);
  
  Future<Either<Failure, Product>> call(int productId) async {
    return await repository.getProductById(productId);
  }
}










