import 'package:equatable/equatable.dart';
import 'order_item.dart';

class Order extends Equatable {
  final int id;
  final int customerId;
  final int statusId;
  final int? pickupPointId;
  final double totalPrice;
  final List<OrderItem> orderItems;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const Order({
    required this.id,
    required this.customerId,
    required this.statusId,
    this.pickupPointId,
    required this.totalPrice,
    this.orderItems = const [],
    this.createdAt,
    this.updatedAt,
  });
  
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(0)} ₽';
  
  String get statusName {
    switch (statusId) {
      case 1:
        return 'Создан';
      case 2:
        return 'В обработке';
      case 3:
        return 'Отправлен';
      case 4:
        return 'Доставлен';
      case 5:
        return 'Отменен';
      default:
        return 'Неизвестно';
    }
  }
  
  @override
  List<Object?> get props => [
    id,
    customerId,
    statusId,
    pickupPointId,
    totalPrice,
    orderItems,
    createdAt,
    updatedAt,
  ];
}










