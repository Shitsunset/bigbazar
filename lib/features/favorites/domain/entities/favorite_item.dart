import '../../../products/domain/entities/product.dart';

class FavoriteItem {
  final DateTime addedAt;
  final Product product;
  
  FavoriteItem({
    required this.addedAt,
    required this.product,
  });
}
