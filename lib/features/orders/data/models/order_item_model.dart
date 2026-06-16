import 'package:json_annotation/json_annotation.dart';
import '../../../products/data/models/file_meta_model.dart';
import '../../domain/entities/order_item.dart';

part 'order_item_model.g.dart';

@JsonSerializable()
class OrderItemModel {
  final int? id;
  @JsonKey(name: 'order_id')
  final int orderId;
  @JsonKey(name: 'product_id')
  final int productId;
  @JsonKey(name: 'product_name')
  final String productName;
  final int quantity;
  final double? price;
  @JsonKey(name: 'price_per_unit')
  final double? pricePerUnit;
  final List<FileMetaModel>? files;
  
  OrderItemModel({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.price,
    this.pricePerUnit,
    this.files,
  });
  
  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$OrderItemModelToJson(this);
  
  OrderItem toEntity() {
    return OrderItem(
      id: id ?? 0,
      orderId: orderId,
      productId: productId,
      productName: productName,
      quantity: quantity,
      price: price ?? pricePerUnit ?? 0,
      files: files?.map((f) => f.toEntity()).toList() ?? [],
    );
  }
}
