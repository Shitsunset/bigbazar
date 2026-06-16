import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/order.dart';
import 'order_item_model.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderModel {
  @JsonKey(name: 'order_id')
  final int? orderId;
  final int? id;
  @JsonKey(name: 'customer_id')
  final int? customerId;
  @JsonKey(name: 'status_id')
  final int? statusId;
  @JsonKey(name: 'status_name')
  final String? statusName;
  @JsonKey(name: 'pickup_point_id')
  final int? pickupPointId;
  @JsonKey(name: 'pickup_point_name')
  final String? pickupPointName;
  @JsonKey(name: 'pickup_point_address')
  final String? pickupPointAddress;
  @JsonKey(name: 'total_price')
  final double? totalPrice;
  @JsonKey(name: 'total_amount')
  final double? totalAmount;
  @JsonKey(name: 'order_items')
  final List<OrderItemModel> orderItems;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'customer_first_name')
  final String? customerFirstName;
  @JsonKey(name: 'customer_last_name')
  final String? customerLastName;
  @JsonKey(name: 'customer_email')
  final String? customerEmail;
  @JsonKey(name: 'customer_phone')
  final int? customerPhone;
  
  OrderModel({
    this.orderId,
    this.id,
    required this.customerId,
    required this.statusId,
    this.statusName,
    this.pickupPointId,
    this.pickupPointName,
    this.pickupPointAddress,
    this.totalPrice,
    this.totalAmount,
    this.orderItems = const [],
    this.createdAt,
    this.updatedAt,
    this.customerFirstName,
    this.customerLastName,
    this.customerEmail,
    this.customerPhone,
  });
  
  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);
  
  Order toEntity({int? fallbackCustomerId}) {
    // Используем fallbackCustomerId если customerId не пришел от сервера
    final finalCustomerId = customerId ?? fallbackCustomerId;
    if (finalCustomerId == null) {
      throw Exception('OrderModel: customerId is required but was null. Response may not contain customer_id field.');
    }
    
    // Если statusId не пришел, используем значение по умолчанию (1 - "Создан")
    final finalStatusId = statusId ?? 1;
    
    final orderIdValue = orderId ?? id;
    if (orderIdValue == null || orderIdValue == 0) {
      throw Exception('OrderModel: order id is required but was null or 0');
    }
    
    return Order(
      id: orderIdValue,
      customerId: finalCustomerId,
      statusId: finalStatusId,
      pickupPointId: pickupPointId,
      totalPrice: totalPrice ?? totalAmount ?? 0,
      orderItems: orderItems.map((item) => item.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
