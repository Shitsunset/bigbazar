# BigBazar - Руководство по настройке и запуску

## 📋 Предварительные требования

Перед началом работы убедитесь, что у вас установлено:

- **Flutter SDK** версии 3.0.0 или выше
- **Dart SDK** версии 3.0.0 или выше
- **Android Studio** (для Android разработки) или **Xcode** (для iOS разработки)
- **Git**

## 🚀 Первоначальная настройка

### 1. Клонирование репозитория

```bash
git clone <your-repository-url>
cd bigbazar
```

### 2. Установка зависимостей

```bash
flutter pub get
```

### 3. Генерация кода

Проект использует code generation для моделей данных. Запустите:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Эта команда создаст все `.g.dart` файлы для:
- JSON сериализации/десериализации
- Freezed моделей (если будут добавлены)

### 4. Проверка установки Flutter

```bash
flutter doctor
```

Убедитесь, что все необходимые компоненты установлены.

## 📱 Запуск приложения

### Android

```bash
flutter run
```

или выберите устройство:

```bash
flutter devices
flutter run -d <device-id>
```

### iOS (только на macOS)

```bash
cd ios
pod install
cd ..
flutter run
```

### Web

```bash
flutter run -d chrome
```

## 🔧 Конфигурация API

API endpoint настроен в файле `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'https://big-bazar.shop/api/v1';
```

Если нужно изменить URL, отредактируйте этот файл.

## 🧪 Тестирование

### Запуск всех тестов

```bash
flutter test
```

### Запуск конкретного теста

```bash
flutter test test/features/auth/data/repositories/auth_repository_impl_test.dart
```

### Тесты с покрытием

```bash
flutter test --coverage
```

Для просмотра HTML отчета (требуется `lcov`):

```bash
# macOS
brew install lcov

# Ubuntu
sudo apt-get install lcov

# Генерация отчета
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## 🏗️ Структура проекта

```
lib/
├── core/                    # Базовая функциональность
│   ├── constants/          # Константы приложения и API
│   ├── errors/             # Обработка ошибок
│   ├── network/            # Dio клиент и перехватчики
│   ├── storage/            # Безопасное хранилище
│   └── utils/              # Вспомогательные утилиты
├── features/               # Модули функциональности
│   ├── auth/              # Аутентификация
│   ├── products/          # Каталог товаров
│   ├── cart/              # Корзина
│   ├── orders/            # Заказы
│   ├── reviews/           # Отзывы
│   ├── pickup_points/     # Пункты выдачи
│   └── profile/           # Профиль
└── routing/               # Навигация
```

Каждый модуль следует Clean Architecture:
- `domain/` - бизнес-логика (entities, repositories, use cases)
- `data/` - источники данных (models, data sources, repository impl)
- `presentation/` - UI (providers, screens, widgets)

## 📦 Основные зависимости

- **flutter_riverpod**: Управление состоянием
- **dio**: HTTP клиент
- **go_router**: Навигация
- **flutter_secure_storage**: Безопасное хранение токенов
- **json_annotation**: JSON сериализация
- **dartz**: Функциональное программирование (Either)
- **cached_network_image**: Кеширование изображений
- **flutter_rating_bar**: Рейтинг товаров

## 🔑 Аутентификация

Приложение использует Bearer Token аутентификацию:

1. При логине токен сохраняется в `flutter_secure_storage`
2. Все последующие запросы автоматически включают токен через interceptor
3. При ответе 401 происходит автоматический logout

### Тестовые учетные данные

Для тестирования используйте учетные данные из вашего backend или создайте нового пользователя через регистрацию.

## 🎨 Разработка UI

Приложение использует Material Design 3. Основные компоненты:

- **NavigationBar**: Нижняя навигация
- **Card**: Карточки товаров и заказов
- **FilledButton/OutlinedButton**: Кнопки действий
- **TextFormField**: Формы ввода

### Настройка темы

Тема приложения настраивается в `lib/app.dart`:

```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.light,
  ),
  useMaterial3: true,
)
```

## 🐛 Отладка

### Логирование

В debug режиме все HTTP запросы логируются автоматически через Dio interceptor.

### Проблемы с кодогенерацией

Если `.g.dart` файлы не генерируются:

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Проблемы с зависимостями

```bash
flutter clean
flutter pub cache clean
flutter pub get
```

## 📱 Сборка релиза

### Android APK

```bash
flutter build apk --release
```

APK будет создан в `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (для Google Play)

```bash
flutter build appbundle --release
```

### iOS (требуется macOS и Apple Developer аккаунт)

```bash
flutter build ios --release
```

## 🔒 Безопасность

- Токены хранятся в `flutter_secure_storage` (Keychain на iOS, EncryptedSharedPreferences на Android)
- Все формы имеют валидацию
- Пароли никогда не логируются
- HTTPS используется для всех API запросов

## 📝 Чек-лист перед релизом

- [ ] Обновить версию в `pubspec.yaml`
- [ ] Запустить все тесты: `flutter test`
- [ ] Проверить отсутствие debug кода
- [ ] Обновить App Bundle ID / Package Name
- [ ] Настроить подписание (Android: keystore, iOS: provisioning profile)
- [ ] Проверить все разрешения в AndroidManifest.xml / Info.plist
- [ ] Создать иконку приложения
- [ ] Создать splash screen
- [ ] Обновить README и CHANGELOG

## ❓ Часто задаваемые вопросы

### Q: Как добавить новый эндпоинт API?

1. Добавьте константу в `api_constants.dart`
2. Создайте метод в соответствующем `remote_data_source.dart`
3. Реализуйте в repository
4. Создайте use case при необходимости

### Q: Как добавить новый экран?

1. Создайте screen в `features/[feature]/presentation/screens/`
2. Добавьте route в `routing/app_router.dart`
3. Настройте navigation

### Q: Ошибка "Unhandled Exception: type 'Null' is not a subtype of type 'String'"

Проверьте маппинг JSON моделей и убедитесь, что все nullable поля помечены как `String?`

## 🤝 Вклад в проект

1. Создайте feature branch: `git checkout -b feature/amazing-feature`
2. Commit изменения: `git commit -m 'Add amazing feature'`
3. Push в branch: `git push origin feature/amazing-feature`
4. Создайте Pull Request

## 📧 Поддержка

По вопросам обращайтесь к команде разработки.

---

**Удачи в разработке! 🚀**










