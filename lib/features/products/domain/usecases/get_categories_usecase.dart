import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../repositories/product_repository.dart';

class GetCategoriesUseCase {
  final ProductRepository repository;
  
  GetCategoriesUseCase(this.repository);
  
  Future<Either<Failure, List<Category>>> call({
    int skip = 0,
    int limit = 100,
    bool? descSort,
    int? categoryId,
    int? parentId,
    bool? isActive,
  }) async {
    return await repository.getCategories(
      skip: skip,
      limit: limit,
      descSort: descSort,
      categoryId: categoryId,
      parentId: parentId,
      isActive: isActive,
    );
  }
}










