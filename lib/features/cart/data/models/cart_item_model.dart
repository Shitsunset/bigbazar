import 'package:json_annotation/json_annotation.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

part 'cart_item_model.g.dart';

@JsonSerializable()
class CartItemModel {
  final int id;
  @JsonKey(name: 'product_id')
  final int productId;
  final int quantity;
  @JsonKey(name: 'cart_id')
  final int? cartId;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'added_at')
  final DateTime? addedAt;
  @JsonKey(name: 'product_name')
  final String? productName;
  @JsonKey(name: 'product_price')
  final double? productPrice;
  
  // Полный объект продукта может приходить или нет
  final ProductModel? product;
  
  CartItemModel({
    required this.id,
    required this.productId,
    required this.quantity,
    this.cartId,
    this.userId,
    this.addedAt,
    this.productName,
    this.productPrice,
    this.product,
  });
  
  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CartItemModelToJson(this);
  
  CartItem toEntity() {
    // Если есть полный объект product - используем его
    if (product != null) {
      return CartItem(
        id: id,
        productId: productId,
        quantity: quantity,
        product: product!.toEntity(),
      );
    }
    
    // Иначе создаем минимальный Product из доступных данных
    final minimalProduct = Product(
      id: productId,
      sellerId: 0,
      categoryId: 0,
      name: productName ?? 'Товар #$productId',
      price: productPrice ?? 0,
      stockQuantity: 1,
      countReviews: 0,
    );
    
    return CartItem(
      id: id,
      productId: productId,
      quantity: quantity,
      product: minimalProduct,
    );
  }
}
