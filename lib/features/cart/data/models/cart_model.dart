import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/cart.dart';
import 'cart_item_model.dart';

part 'cart_model.g.dart';

@JsonSerializable()
class CartModel {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final List<CartItemModel> items;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  CartModel({
    required this.id,
    required this.userId,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });
  
  factory CartModel.fromJson(Map<String, dynamic> json) =>
      _$CartModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CartModelToJson(this);
  
  Cart toEntity() {
    return Cart(
      id: id,
      userId: userId,
      items: items.map((item) => item.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}










