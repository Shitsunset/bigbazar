class ApiConstants {
  /// Продакшен-хост (Israel). API и статика через nginx на этом домене.
  static const String publicOrigin = 'https://bigbazar.co.il';

  static const String baseUrl = '$publicOrigin/api';
  static const String filesBaseUrl = '$publicOrigin/api/';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Endpoints (API использует /v1/ prefix)
  // ВАЖНО: trailing slash обязателен для списочных endpoints!
  static const String users = '/v1/users/';
  static const String login = '/v1/users/login';
  static const String register = '/v1/users/register';
  static const String me = '/v1/users/me';
  static const String resetPassword = '/v1/users/reset-password/';
  
  static const String products = '/v1/products/';
  static const String categories = '/v1/categories/';
  // Корзина/избранное — «мои» ресурсы по JWT (без user_id в path). Trailing slash обязателен.
  static const String cart = '/v1/products/cart/';
  static const String cartItems = '/v1/products/cart/items';
  static const String orders = '/v1/orders/';
  static const String reviews = '/v1/reviews/';
  static const String pickupPoints = '/v1/pickup-points/';
  
  // Favorites (wishlist)
  static const String favorites = '/v1/products/favorites/';
  static const String favoriteItems = '/v1/products/favorites/items';
  
  // Pagination
  static const int defaultLimit = 20;
  static const int defaultSkip = 0;
}

