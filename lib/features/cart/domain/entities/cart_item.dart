import 'package:equatable/equatable.dart';
import '../../../products/domain/entities/product.dart';

class CartItem extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final Product product;
  
  const CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.product,
  });
  
  double get totalPrice => product.price * quantity;
  
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(0)} ₽';
  
  @override
  List<Object?> get props => [id, productId, quantity, product];
}










