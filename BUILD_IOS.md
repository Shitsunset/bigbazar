# Инструкция по сборке IPA для iOS

## Требования
- macOS с установленным Xcode
- Apple Developer Account (для подписи приложения)
- Flutter SDK

## Шаг 1: Настройка проекта в Xcode

1. Откройте проект в Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. В Xcode:
   - Выберите проект **Runner** в левом навигаторе
   - Выберите target **Runner**
   - Перейдите на вкладку **"Signing & Capabilities"**
   - Выберите вашу команду (Team) из Apple Developer Account
   - Убедитесь, что **Bundle Identifier** уникален (например: `com.yourcompany.bigbazar`)
   - Включите **"Automatically manage signing"** (если доступно)

## Шаг 2: Обновление версии приложения

В файле `pubspec.yaml` убедитесь, что версия указана правильно:
```yaml
version: 1.0.0+1
```
Где `1.0.0` - версия приложения, `+1` - build number.

## Шаг 3: Сборка IPA

Выполните команду:
```bash
flutter build ipa
```

### Дополнительные опции:

**Для release сборки с конкретным build number:**
```bash
flutter build ipa --build-number=2
```

**Для указания конкретной конфигурации:**
```bash
flutter build ipa --release
```

**Для экспорта без автоматической загрузки в App Store:**
```bash
flutter build ipa --export-method=ad-hoc
# или
flutter build ipa --export-method=enterprise
# или
flutter build ipa --export-method=development
```

## Шаг 4: Найти готовый IPA файл

После успешной сборки IPA файл будет находиться в:
```
build/ios/ipa/bigbazar.ipa
```

## Шаг 5: Установка на устройство (для тестирования)

### Через Xcode:
1. Откройте Xcode → Window → Devices and Simulators
2. Подключите iPhone через USB
3. Перетащите IPA файл в список приложений устройства

### Через Finder (macOS Catalina и новее):
1. Подключите iPhone через USB
2. Откройте Finder
3. Выберите ваше устройство
4. Перетащите IPA файл в окно Finder

### Через TestFlight:
1. Загрузите IPA в App Store Connect
2. Добавьте тестировщиков в TestFlight
3. Они получат приглашение для установки

## Возможные проблемы и решения

### Ошибка: "No valid code signing certificates found"
**Решение:** 
- Убедитесь, что у вас есть действительный сертификат разработчика
- В Xcode: Preferences → Accounts → выберите ваш Apple ID → Download Manual Profiles

### Ошибка: "Bundle identifier is already in use"
**Решение:**
- Измените Bundle Identifier в Xcode на уникальный
- Или используйте существующий Bundle ID, если у вас есть доступ к нему

### Ошибка: "Provisioning profile doesn't match"
**Решение:**
- В Xcode: Signing & Capabilities → выберите правильный Team
- Убедитесь, что Bundle Identifier совпадает с профилем

## Альтернативные методы сборки

### Через Xcode напрямую:
1. Откройте `ios/Runner.xcworkspace` в Xcode
2. Product → Archive
3. После архивации: Distribute App → выберите метод распространения
4. Следуйте инструкциям мастера

### Через командную строку (xcodebuild):
```bash
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -archivePath build/Runner.xcarchive \
  archive
```

## Полезные команды

**Проверка настроек iOS:**
```bash
flutter doctor -v
```

**Очистка предыдущих сборок:**
```bash
flutter clean
cd ios
pod install
cd ..
flutter pub get
```

**Проверка доступных устройств:**
```bash
flutter devices
```

## Примечания

- Для публикации в App Store нужен платный аккаунт Apple Developer ($99/год)
- Для тестирования на реальных устройствах можно использовать бесплатный аккаунт (с ограничениями)
- IPA файл можно установить только на устройства, указанные в provisioning profile (для ad-hoc сборки)



