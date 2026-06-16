import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_response.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthResponse>> login({
    required String email,
    required String password,
  });
  
  Future<Either<Failure, AuthResponse>> register({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    int roleId = 3, // Default to customer
  });
  
  Future<Either<Failure, User>> getMe();
  
  Future<Either<Failure, User>> updateProfile({
    required int userId,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    int? roleId,
    bool? isActive,
  });
  
  Future<Either<Failure, void>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  });
  
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String newPassword,
  });
  
  Future<Either<Failure, void>> logout();
  
  Future<bool> isAuthenticated();
  
  Future<String?> getAccessToken();
}










