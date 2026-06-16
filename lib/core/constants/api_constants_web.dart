import 'api_constants.dart';

// Для Web версии можно использовать CORS proxy
class ApiConstantsWeb {
  // Вариант 1: Прямой доступ (работает если сервер поддерживает CORS)
  static const String baseUrl = ApiConstants.baseUrl;
  
  // Вариант 2: Через CORS proxy (если прямой доступ не работает)
  // static const String baseUrl = 'https://cors-anywhere.herokuapp.com/https://bigbazar.co.il/api';
  
  // Вариант 3: Через ваш собственный прокси сервер
  // static const String baseUrl = 'http://localhost:8080/api'; // настройте локальный прокси
}










