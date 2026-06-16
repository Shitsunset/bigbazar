import '../constants/app_constants.dart';

class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email обязателен';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Неверный формат email';
    }
    
    return null;
  }
  
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пароль обязателен';
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return 'Пароль должен содержать минимум ${AppConstants.minPasswordLength} символов';
    }
    
    if (value.length > AppConstants.maxPasswordLength) {
      return 'Пароль слишком длинный';
    }
    
    return null;
  }
  
  static String? required(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName обязателен';
    }
    return null;
  }
  
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Номер телефона обязателен';
    }
    
    // Remove spaces, dashes, parentheses
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    
    if (cleaned.length < 10) {
      return 'Неверный формат номера телефона';
    }
    
    return null;
  }
  
  static String? price(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    
    final price = double.tryParse(value);
    if (price == null || price < 0) {
      return 'Неверная цена';
    }
    
    return null;
  }
  
  static String? quantity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Количество обязательно';
    }
    
    final quantity = int.tryParse(value);
    if (quantity == null || quantity <= 0) {
      return 'Количество должно быть больше 0';
    }
    
    return null;
  }
}










