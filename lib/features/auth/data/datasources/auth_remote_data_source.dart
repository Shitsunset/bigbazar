import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });
  
  Future<AuthResponseModel> register({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    required int roleId,
  });
  
  Future<UserModel> getMe();
  
  Future<UserModel> updateProfile({
    required int userId,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    int? roleId,
    bool? isActive,
  });
  
  Future<void> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  });
  
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;
  
  AuthRemoteDataSourceImpl(this.dio);
  
  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      return AuthResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<AuthResponseModel> register({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    required int roleId,
  }) async {
    // Регистрация пользователя (API возвращает только данные пользователя без токена)
    await dio.post(
      ApiConstants.register,
      data: {
        'email': email,
        'phone': phone,
        'password': password,
        'first_name': firstName,
        'last_name': lastName,
        'role_id': roleId,
      },
    );
    
    // После регистрации сразу выполняем вход
    return await login(email: email, password: password);
  }
  
  @override
  Future<UserModel> getMe() async {
    try {
      final response = await dio.get(ApiConstants.me);
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<UserModel> updateProfile({
    required int userId,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    int? roleId,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{};
      
      if (email != null) data['email'] = email;
      if (firstName != null) data['first_name'] = firstName;
      if (lastName != null) data['last_name'] = lastName;
      if (phone != null) data['phone'] = phone;
      if (roleId != null) data['role_id'] = roleId;
      if (isActive != null) data['is_active'] = isActive;
      
      final response = await dio.patch(
        '${ApiConstants.users}/$userId',
        data: data,
      );
      
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<void> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await dio.patch(
        '${ApiConstants.users}/$userId/password',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
  
  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      await dio.post(
        ApiConstants.resetPassword,
        queryParameters: {
          'email': email,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw extractException(e);
    }
  }
}

