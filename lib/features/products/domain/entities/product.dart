import 'package:equatable/equatable.dart';
import 'file_meta.dart';

class Product extends Equatable {
  final int id;
  final int sellerId;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final double? rating;
  final int countReviews;
  final List<FileMeta> files;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const Product({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.rating,
    this.countReviews = 0,
    this.files = const [],
    this.createdAt,
    this.updatedAt,
  });
  
  FileMeta? get mainImage {
    try {
      return files.firstWhere((file) => file.isMain);
    } catch (e) {
      return files.isNotEmpty ? files.first : null;
    }
  }
  
  bool get inStock => stockQuantity > 0;
  
  String get formattedPrice => '${price.toStringAsFixed(0)} ₽';
  
  @override
  List<Object?> get props => [
    id,
    sellerId,
    categoryId,
    name,
    description,
    price,
    stockQuantity,
    rating,
    countReviews,
    files,
    createdAt,
    updatedAt,
  ];
}










