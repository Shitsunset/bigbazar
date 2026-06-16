import 'package:equatable/equatable.dart';
import 'cart_item.dart';

class Cart extends Equatable {
  final int id;
  final int userId;
  final List<CartItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const Cart({
    required this.id,
    required this.userId,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });
  
  double get totalPrice {
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }
  
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(0)} ₽';
  
  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
  
  bool get isEmpty => items.isEmpty;
  
  @override
  List<Object?> get props => [id, userId, items, createdAt, updatedAt];
}










