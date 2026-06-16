import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/favorite_item.dart';
import 'favorite_product_model.dart';

part 'favorite_item_model.g.dart';

@JsonSerializable()
class FavoriteItemModel {
  @JsonKey(name: 'added_at')
  final DateTime addedAt;
  final FavoriteProductModel product;
  
  FavoriteItemModel({
    required this.addedAt,
    required this.product,
  });
  
  factory FavoriteItemModel.fromJson(Map<String, dynamic> json) {
    return FavoriteItemModel(
      addedAt: DateTime.parse(json['added_at'] as String),
      product: FavoriteProductModel.fromJson(json['product'] as Map<String, dynamic>),
    );
  }
  
  Map<String, dynamic> toJson() => _$FavoriteItemModelToJson(this);
  
  FavoriteItem toEntity() {
    return FavoriteItem(
      addedAt: addedAt,
      product: product.toEntity(),
    );
  }
}
