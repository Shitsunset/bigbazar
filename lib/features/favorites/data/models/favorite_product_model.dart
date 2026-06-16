import '../../../products/data/models/file_meta_model.dart';
import '../../../products/domain/entities/product.dart';

/// Модель продукта для избранного (отличается от основного ProductModel)
/// API возвращает другую структуру для продуктов в избранном
class FavoriteProductModel {
  final int id;
  @Deprecated('API не возвращает seller_id для избранного')
  final int sellerId;
  final int categoryId;
  final String? categoryName;
  final String name;
  final double price;
  final int stockQuantity;
  final double? rating;
  final int countReviews;
  final List<FileMetaModel>? files;
  
  FavoriteProductModel({
    required this.id,
    this.sellerId = 0, // API не возвращает seller_id для избранного
    required this.categoryId,
    this.categoryName,
    required this.name,
    required this.price,
    required this.stockQuantity,
    this.rating,
    this.countReviews = 0,
    this.files,
  });
  
  factory FavoriteProductModel.fromJson(Map<String, dynamic> json) {
    return FavoriteProductModel(
      id: json['id'] as int,
      sellerId: json['seller_id'] as int? ?? 0,
      categoryId: json['category_id'] as int,
      categoryName: json['category_name'] as String?,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      stockQuantity: json['stock_quantity'] as int,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      countReviews: json['count_reviews'] as int? ?? 0,
      files: _parseFiles(json['files']),
    );
  }
  
  static List<FileMetaModel>? _parseFiles(dynamic filesData) {
    if (filesData == null) return null;
    if (filesData is! List) return null;
    
    try {
      return filesData
          .where((e) => e != null && e is Map<String, dynamic>)
          .map((e) {
            try {
              return FileMetaModel.fromJson(e as Map<String, dynamic>);
            } catch (err) {
              return null;
            }
          })
          .where((e) => e != null)
          .cast<FileMetaModel>()
          .toList();
    } catch (e) {
      return null;
    }
  }
  
  Product toEntity() {
    return Product(
      id: id,
      sellerId: sellerId,
      categoryId: categoryId,
      name: name,
      description: null,
      price: price,
      stockQuantity: stockQuantity,
      rating: rating,
      countReviews: countReviews,
      files: files?.map((f) => f.toEntity()).toList() ?? [],
      createdAt: null,
      updatedAt: null,
    );
  }
}
