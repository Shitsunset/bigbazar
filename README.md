# BigBazar - Marketplace Mobile Application

Production-ready cross-platform mobile application for BigBazar marketplace built with Flutter and Clean Architecture.

## 🏗️ Architecture

The project follows Clean Architecture principles with clear separation of concerns:

```
lib/
├── core/                    # Core functionality
│   ├── constants/          # App & API constants
│   ├── errors/             # Error handling (failures, exceptions)
│   ├── network/            # Dio client with interceptors
│   ├── storage/            # Secure storage
│   └── utils/              # Validators, debouncer, etc.
├── features/               # Feature modules
│   ├── auth/              # Authentication & user management
│   ├── products/          # Products catalog & categories
│   ├── cart/              # Shopping cart
│   ├── orders/            # Order management
│   ├── reviews/           # Product reviews
│   ├── pickup_points/     # Pickup points
│   └── profile/           # User profile
└── routing/               # Navigation (go_router)
```

Each feature follows Clean Architecture layers:
- **Domain**: Entities, Repositories (interfaces), Use Cases
- **Data**: DTOs, Data Sources, Repository Implementations, Mappers
- **Presentation**: Providers (Riverpod), Screens, Widgets

## 🚀 Features

### MVP Functionality
- ✅ User Registration & Login
- ✅ Profile Management ("Me")
- ✅ Product Catalog
  - Categories with filters
  - Product list with pagination
  - Product details with gallery
  - Filters: category, price range
- ✅ Shopping Cart
  - Add/update/remove items
  - Quantity management
- ✅ Orders
  - Create order from cart
  - Order history
  - Order status tracking
- ✅ Reviews
  - View product reviews
  - Rating display
- ✅ Pickup Points
  - List of pickup points
  - Filter by city
  - Select pickup point for order

## 🛠️ Tech Stack

- **Flutter SDK**: ^3.0.0
- **State Management**: Riverpod 2.4.9
- **Networking**: Dio 5.4.0
- **Navigation**: go_router 13.0.0
- **Storage**: flutter_secure_storage 9.0.0
- **UI Components**: Material 3
- **Code Generation**: freezed, json_serializable, build_runner
- **Testing**: flutter_test, mocktail
- **Functional Programming**: dartz

## 📦 Setup & Installation

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / Xcode (for running on emulators)

### Installation Steps

1. **Clone the repository**
```bash
git clone <repository-url>
cd bigbazar
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code (for models)**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**
```bash
# Android
flutter run

# iOS
flutter run

# Web
flutter run -d chrome
```

## 🔑 API Configuration

Base URL: `https://big-bazar.shop/api/v1`

The API configuration is located in `lib/core/constants/api_constants.dart`.

### Authentication
- The app uses Bearer token authentication
- Tokens are securely stored using `flutter_secure_storage`
- Auth interceptor automatically adds tokens to requests
- 401 responses trigger automatic logout

## 🧪 Testing

Run all tests:
```bash
flutter test
```

Run specific test file:
```bash
flutter test test/features/auth/data/repositories/auth_repository_impl_test.dart
```

Run tests with coverage:
```bash
flutter test --coverage
```

## 📱 Screens Overview

### Authentication
- **Login Screen**: Email/password authentication
- **Register Screen**: New user registration

### Main Navigation (Bottom Tabs)
1. **Catalog**: Browse products and categories
2. **Cart**: Manage cart items
3. **Orders**: View order history
4. **Profile**: User profile management

### Additional Screens
- **Product Details**: Product information, images, reviews
- **Pickup Point Selector**: Choose delivery point
- **Splash Screen**: Initial loading screen

## 🔒 Security Features

- Secure token storage using `flutter_secure_storage`
- Automatic token refresh handling
- Input validation on all forms
- Error boundary with user-friendly messages
- Network request logging (debug mode only)

## 🎨 UI/UX Features

- Material Design 3
- Minimalist, clean interface
- Responsive layouts
- Pull-to-refresh on lists
- Infinite scroll pagination
- Loading states
- Error states with retry
- Empty states

## 📝 Code Quality

- Clean Architecture principles
- SOLID principles
- Repository pattern
- Use Case pattern for business logic
- Dependency Injection with Riverpod
- Error handling with Either<Failure, Success>
- Form validation
- Unit tests for core functionality

## 🔧 Configuration

### Roles
- Admin: `roleId = 1`
- Seller: `roleId = 2`
- Customer: `roleId = 3` (default)

### Pagination
- Default limit: 20 items
- Default skip: 0

### Validation Rules
- Email: Standard email format
- Password: Minimum 6 characters
- Phone: Minimum 10 digits

## 🚧 Future Enhancements

- Profile editing functionality
- Password change
- Address management
- Product search
- Wishlist
- Push notifications
- Dark mode
- Localization (i18n)
- Offline mode with local caching

## 📄 License

Copyright © 2024 BigBazar. All rights reserved.

## 👥 Development Team

Built by senior mobile engineers following industry best practices.

---

For questions or support, please contact the development team.










