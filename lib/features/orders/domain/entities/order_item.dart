import 'package:equatable/equatable.dart';
import '../../../products/domain/entities/file_meta.dart';

class OrderItem extends Equatable {
  final int id;
  final int orderId;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final List<FileMeta> files;
  
  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.files = const [],
  });
  
  double get totalPrice => price * quantity;
  
  FileMeta? get mainImage {
    try {
      return files.firstWhere((file) => file.isMain);
    } catch (e) {
      return files.isNotEmpty ? files.first : null;
    }
  }
  
  @override
  List<Object?> get props => [id, orderId, productId, productName, quantity, price, files];
}










