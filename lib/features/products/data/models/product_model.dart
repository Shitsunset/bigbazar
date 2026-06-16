import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/product.dart';
import 'file_meta_model.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductModel {
  final int id;
  @JsonKey(name: 'seller_id')
  final int sellerId;
  @JsonKey(name: 'category_id')
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  @JsonKey(name: 'stock_quantity')
  final int stockQuantity;
  final double? rating;
  @JsonKey(name: 'count_reviews')
  final int countReviews;
  final List<FileMetaModel>? files;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  ProductModel({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.rating,
    this.countReviews = 0,
    this.files,
    this.createdAt,
    this.updatedAt,
  });
  
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      sellerId: json['seller_id'] as int,
      categoryId: json['category_id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      stockQuantity: json['stock_quantity'] as int,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      countReviews: json['count_reviews'] as int? ?? 0,
      files: _parseFiles(json['files']),
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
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
  
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
  
  Product toEntity() {
    return Product(
      id: id,
      sellerId: sellerId,
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      stockQuantity: stockQuantity,
      rating: rating,
      countReviews: countReviews,
      files: files?.map((f) => f.toEntity()).toList() ?? [],
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
