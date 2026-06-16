# BigBazar API Endpoints

Base URL: `https://big-bazar.shop/api/v1`

## ✅ Реализованные эндпоинты:

### 🔐 Authentication (Auth)

#### Регистрация
```
POST /users/register
Body: {
  "email": "string",
  "phone": "string",
  "password": "string",
  "first_name": "string",
  "last_name": "string",
  "role_id": 3
}
Response: User object (затем автоматический login)
```

#### Вход
```
POST /users/login
Body: {
  "email": "string",
  "password": "string"
}
Response: {
  "access_token": "string",
  "token_type": "Bearer",
  "user": { User object }
}
```

#### Получить текущего пользователя
```
GET /users/me
Headers: Authorization: Bearer {token}
Response: User object
```

#### Обновить профиль
```
PATCH /users/{user_id}
Body: {
  "email": "string",
  "first_name": "string",
  "last_name": "string",
  "phone": "string"
}
```

#### Сменить пароль
```
PATCH /users/{user_id}/password
Body: {
  "old_password": "string",
  "new_password": "string"
}
```

---

### 🛍️ Products (Товары)

#### Получить список товаров
```
GET /products/
Query params:
  - skip: int (default: 0)
  - limit: int (default: 20)
  - seller_id: int (optional)
  - category_id: int (optional)
  - min_price: float (optional)
  - max_price: float (optional)

Response: Array of Product objects
```

#### Получить товар по ID
```
GET /products/{product_id}
Response: Product object with files, rating, count_reviews
```

#### Создать товар (только для seller/admin)
```
POST /products/
Body: {
  "seller_id": int,
  "category_id": int,
  "name": "string",
  "description": "string",
  "price": float,
  "stock_quantity": int
}
```

---

### 📂 Categories (Категории)

#### Получить категории
```
GET /categories/
Query params:
  - skip: int (default: 0)
  - limit: int (default: 100)
  - is_active: bool (optional)
  - parent_id: int (optional)

Response: Array of Category objects
```

---

### 🛒 Cart (Корзина)

#### Создать корзину
```
POST /products/cart/
Body: {
  "user_id": int
}
```

#### Получить корзину пользователя
```
GET /products/cart/{user_id}
Response: {
  "id": int,
  "user_id": int,
  "items": [
    {
      "id": int,
      "product_id": int,
      "quantity": int,
      "product": { Product object with files }
    }
  ]
}
```

#### Добавить товар в корзину
```
POST /products/cart/items
Body: {
  "user_id": int,
  "product_id": int,
  "quantity": int
}
```

#### Обновить количество товара
```
PATCH /products/cart/items
Body: {
  "user_id": int,
  "product_id": int,
  "quantity": int
}
```

#### Удалить товар из корзины
```
DELETE /products/cart/items/{item_id}
```

---

### 📦 Orders (Заказы)

#### Получить заказы
```
GET /orders/
Query params:
  - skip: int
  - limit: int
  - customer_id: int (optional)
  - pickup_point_id: int (optional)

Response: Array of Order objects with order_items
```

#### Создать заказ из корзины
```
POST /orders/{cart_id}
Query params:
  - pickup_point_id: int

Response: Order object
```

#### Создать заказ напрямую
```
POST /orders/
Body: {
  "product_id": int,
  "quantity": int,
  "customer_id": int,
  "pickup_point_id": int
}
```

#### Обновить заказ (admin/operator)
```
PATCH /orders/{order_id}
Body: {
  "status_id": int,
  "pickup_point_id": int
}
```

---

### ⭐ Reviews (Отзывы)

#### Получить отзывы
```
GET /reviews/
Query params:
  - skip: int
  - limit: int
  - product_id: int (optional)
  - user_id: int (optional)

Response: Array of Review objects
```

#### Создать отзыв
```
POST /reviews/
Body: {
  "rating": int (1-5),
  "comment": "string",
  "product_id": int,
  "user_id": int
}
```

#### Обновить отзыв
```
PATCH /reviews/products/{product_id}/users/{user_id}
Body: {
  "rating": int,
  "comment": "string"
}
```

#### Удалить отзыв
```
DELETE /reviews/products/{product_id}/users/{user_id}
```

---

### 📍 Pickup Points (Пункты выдачи)

#### Получить пункты выдачи
```
GET /pickup-points/
Query params:
  - skip: int
  - limit: int
  - city: string (optional)
  - is_active: bool (optional)

Response: Array of PickupPoint objects
```

#### Получить пункт по ID
```
GET /pickup-points/{pickup_point_id}
```

#### Получить пункты пользователя
```
GET /pickup-points/user/{user_id}
```

---

## 🔄 Как работает приложение:

### 1. При запуске:
- Проверяется токен в secure storage
- Если есть → `/users/me` → главный экран
- Если нет → экран логина

### 2. После логина:
- Сохраняется `access_token` в secure storage
- Все последующие запросы автоматически содержат `Authorization: Bearer {token}`

### 3. Главный экран (Каталог):
```
GET /categories/?is_active=true
GET /products/?skip=0&limit=20
```

### 4. Фильтрация товаров:
```
GET /products/?category_id={id}&min_price={min}&max_price={max}
```

### 5. Детали товара:
```
GET /products/{id}
GET /reviews/?product_id={id}
```

### 6. Добавление в корзину:
```
POST /products/cart/items
{
  "user_id": current_user_id,
  "product_id": selected_product_id,
  "quantity": 1
}
```

### 7. Просмотр корзины:
```
GET /products/cart/{user_id}
```

### 8. Оформление заказа:
```
GET /pickup-points/?is_active=true
POST /orders/{cart_id}?pickup_point_id={selected_point_id}
```

### 9. Мои заказы:
```
GET /orders/?customer_id={user_id}
```

---

## ⚙️ Особенности реализации:

### Автоматическая аутентификация:
- `AuthInterceptor` добавляет токен ко всем запросам
- При 401 ошибке автоматический logout

### Обработка ошибок:
- 400: Валидация (показываем детали)
- 401: Unauthorized (logout + redirect to login)
- 403: Forbidden (нет прав)
- 404: Not Found
- 422: Validation errors (показываем по полям)
- 500: Server Error

### Пагинация:
- Все списки поддерживают `skip` и `limit`
- Infinite scroll в ProductsScreen
- Pull-to-refresh для обновления

### Кеширование:
- Изображения кешируются через `cached_network_image`
- Токен хранится в `flutter_secure_storage`

---

## 🎯 Статус реализации:

✅ Все эндпоинты реализованы
✅ Clean Architecture
✅ Error handling
✅ Authentication
✅ Pagination
✅ Filtering
✅ Image caching
✅ Secure token storage
✅ Auto-refresh token handling

---

## 🚀 Запуск приложения:

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run -d chrome
```

Приложение готово к работе с API!










