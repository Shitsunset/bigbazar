import 'dart:convert';
import 'package:bigbazar/features/products/data/models/product_model.dart';
import 'package:bigbazar/features/products/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tProductModel = ProductModel(
    id: 1,
    sellerId: 2,
    categoryId: 3,
    name: 'Test Product',
    description: 'Test Description',
    price: 99.99,
    stockQuantity: 10,
    rating: 4.5,
    countReviews: 5,
  );

  group('ProductModel', () {
    test('should be a subtype of Product entity', () {
      // assert
      expect(tProductModel.toEntity(), isA<Product>());
    });

    test('should return a valid model from JSON', () {
      // arrange
      final Map<String, dynamic> jsonMap = {
        'id': 1,
        'seller_id': 2,
        'category_id': 3,
        'name': 'Test Product',
        'description': 'Test Description',
        'price': 99.99,
        'stock_quantity': 10,
        'rating': 4.5,
        'count_reviews': 5,
        'files': [],
      };

      // act
      final result = ProductModel.fromJson(jsonMap);

      // assert
      expect(result, isA<ProductModel>());
      expect(result.id, 1);
      expect(result.name, 'Test Product');
      expect(result.price, 99.99);
    });

    test('should return a valid JSON map from model', () {
      // act
      final result = tProductModel.toJson();

      // assert
      expect(result, isA<Map<String, dynamic>>());
      expect(result['id'], 1);
      expect(result['name'], 'Test Product');
      expect(result['price'], 99.99);
      expect(result['seller_id'], 2);
      expect(result['category_id'], 3);
    });

    test('should correctly convert to entity', () {
      // act
      final entity = tProductModel.toEntity();

      // assert
      expect(entity.id, tProductModel.id);
      expect(entity.name, tProductModel.name);
      expect(entity.price, tProductModel.price);
      expect(entity.stockQuantity, tProductModel.stockQuantity);
      expect(entity.rating, tProductModel.rating);
    });
  });
}










