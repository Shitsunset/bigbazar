import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// Вспомогательная функция для извлечения исключения из DioException
Exception extractException(DioException error) {
  if (kDebugMode) {
    debugPrint('extractException: type=${error.type}, error=${error.error}, message=${error.message}');
  }
  
  // Если interceptor уже преобразовал ошибку, используем её
  if (error.error is Exception) {
    if (kDebugMode) {
      debugPrint('Using exception from interceptor: ${error.error}');
    }
    return error.error as Exception;
  }
  
  // Если исключение не было преобразовано interceptor'ом, преобразуем сами
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return NetworkException('Превышено время ожидания соединения');
    
    case DioExceptionType.connectionError:
      final message = error.message ?? '';
      if (message.contains('Failed host lookup') || 
          message.contains('Network is unreachable')) {
        return NetworkException('Нет подключения к интернету. Проверьте соединение.');
      }
      return NetworkException('Ошибка подключения к серверу. Проверьте интернет-соединение.');
    
    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode ?? 500;
      final data = error.response?.data;
      String message = 'Ошибка сервера';
      
      if (data is Map) {
        if (data.containsKey('detail')) {
          message = data['detail'].toString();
        } else if (data.containsKey('message')) {
          message = data['message'].toString();
        }
      }
      
      return ServerException(message, statusCode: statusCode);
    
    case DioExceptionType.cancel:
      return NetworkException('Запрос был отменен');
    
    default:
      return NetworkException('Неизвестная ошибка: ${error.message ?? error.type}');
  }
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      // По умолчанию Dio считает успехом только 2xx — тогда 401/403 идут в onError,
      // ErrorInterceptor выставляет UnauthorizedException и очищает токен.
      // Раньше здесь принимались все коды < 600: 401 шёл как «успешный» ответ без onError,
      // парсинг JSON ломался, сессия не сбрасывалась — возможны зависания и «вечная загрузка».
    ),
  );
  
  // Add interceptors (порядок важен!)
  // AuthInterceptor должен быть первым, чтобы добавить токен перед запросом
  dio.interceptors.add(AuthInterceptor(ref.watch(secureStorageProvider)));
  // ErrorInterceptor должен быть последним, чтобы обработать все ошибки
  dio.interceptors.add(ErrorInterceptor(ref));
  
  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    ));
  }
  
  return dio;
});

class AuthInterceptor extends Interceptor {
  final SecureStorage _storage;
  
  AuthInterceptor(this._storage);
  
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(AppConstants.accessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

class ErrorInterceptor extends Interceptor {
  final Ref _ref;
  
  ErrorInterceptor(this._ref);
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    Exception exception;
    
    if (kDebugMode) {
      debugPrint('DioException: type=${err.type}, message=${err.message}, error=${err.error}');
    }
    
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        exception = NetworkException('Превышено время ожидания соединения');
        break;
      
      case DioExceptionType.connectionError:
        final message = err.message ?? '';
        if (kDebugMode) {
          debugPrint('Connection error details: $message');
        }
        if (message.contains('Failed host lookup') || 
            message.contains('Network is unreachable') ||
            message.contains('SocketException')) {
          exception = NetworkException('Нет подключения к интернету. Проверьте соединение.');
        } else {
          exception = NetworkException('Ошибка подключения к серверу. Проверьте интернет-соединение.');
        }
        break;
      
      case DioExceptionType.badResponse:
        try {
          _handleStatusCode(err.response);
          // Если _handleStatusCode не выбросил исключение, используем стандартное
          exception = ServerException('Ошибка сервера', statusCode: err.response?.statusCode ?? 500);
        } catch (e) {
          // Если уже выброшено исключение, передаем его дальше
          if (e is Exception) {
            handler.reject(DioException(
              requestOptions: err.requestOptions,
              error: e,
              type: err.type,
              response: err.response,
            ));
          } else {
            handler.reject(err);
          }
          return;
        }
        break;
      
      case DioExceptionType.cancel:
        exception = NetworkException('Запрос был отменен');
        break;
      
      default:
        exception = NetworkException('Неизвестная ошибка: ${err.type}\n${err.message ?? ''}');
    }
    
    handler.reject(DioException(
      requestOptions: err.requestOptions,
      error: exception,
      type: err.type,
      response: err.response,
    ));
  }
  
  void _handleStatusCode(Response? response) {
    if (response == null) {
      throw ServerException('Нет ответа от сервера');
    }
    
    final statusCode = response.statusCode;
    final data = response.data;
    String message = 'Ошибка сервера';
    
    if (data is Map && data.containsKey('detail')) {
      message = data['detail'].toString();
    } else if (data is Map && data.containsKey('message')) {
      message = data['message'].toString();
    }
    
    switch (statusCode) {
      case 400:
        // Более понятные сообщения для типичных ошибок 400
        if (message.toLowerCase().contains('email already exists') || 
            message.toLowerCase().contains('already registered')) {
          throw ServerException('Этот email уже зарегистрирован. Попробуйте войти или используйте другой email.', statusCode: 400);
        }
        throw ServerException(message, statusCode: 400);
      
      case 401:
        // Handle unauthorized - clear token
        _ref.read(secureStorageProvider).delete(AppConstants.accessTokenKey);
        throw UnauthorizedException(message);
      
      case 403:
        throw ServerException('Доступ запрещен', statusCode: 403);
      
      case 404:
        throw ServerException('Ресурс не найден', statusCode: 404);
      
      case 422:
        Map<String, dynamic>? errors;
        if (data is Map && data.containsKey('detail')) {
          final detail = data['detail'];
          if (detail is List) {
            errors = {};
            for (var error in detail) {
              if (error is Map && error.containsKey('loc') && error.containsKey('msg')) {
                final loc = error['loc'] as List;
                final field = loc.length > 1 ? loc[1].toString() : 'unknown';
                errors[field] = error['msg'];
              }
            }
          }
        }
        throw ValidationException(message, errors: errors);
      
      case 500:
      case 502:
      case 503:
        throw ServerException('Ошибка сервера. Попробуйте позже', statusCode: statusCode);
      
      default:
        throw ServerException(message, statusCode: statusCode);
    }
  }
}

