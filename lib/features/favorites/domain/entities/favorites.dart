import 'favorite_item.dart';

class Favorites {
  final int userId;
  final List<FavoriteItem> items;
  
  Favorites({
    required this.userId,
    this.items = const [],
  });
  
  bool containsProduct(int productId) {
    return items.any((item) => item.product.id == productId);
  }
}
