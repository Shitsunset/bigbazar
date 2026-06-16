import 'package:dartz/dartz.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/auth_response.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorage secureStorage;
  
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });
  
  @override
  Future<Either<Failure, AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.login(
        email: email,
        password: password,
      );
      
      final authResponse = response.toEntity();
      
      // Save token and user data
      await secureStorage.write(
        AppConstants.accessTokenKey,
        authResponse.accessToken,
      );
      await secureStorage.write(
        AppConstants.userIdKey,
        authResponse.user.id.toString(),
      );
      await secureStorage.write(
        AppConstants.userRoleKey,
        authResponse.user.roleId.toString(),
      );
      
      return Right(authResponse);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, AuthResponse>> register({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    int roleId = 3,
  }) async {
    try {
      final response = await remoteDataSource.register(
        email: email,
        phone: phone,
        password: password,
        firstName: firstName,
        lastName: lastName,
        roleId: roleId,
      );
      
      final authResponse = response.toEntity();
      
      // Save token and user data
      await secureStorage.write(
        AppConstants.accessTokenKey,
        authResponse.accessToken,
      );
      await secureStorage.write(
        AppConstants.userIdKey,
        authResponse.user.id.toString(),
      );
      await secureStorage.write(
        AppConstants.userRoleKey,
        authResponse.user.roleId.toString(),
      );
      
      return Right(authResponse);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, User>> getMe() async {
    try {
      final token = await secureStorage.read(AppConstants.accessTokenKey);
      if (token == null || token.isEmpty) {
        return const Left(UnauthorizedFailure('Нет сохранённой сессии'));
      }

      final userModel = await remoteDataSource.getMe();
      final user = userModel.toEntity();

      // Корзина/избранное читают user_id из storage — синхронизируем после /me
      await secureStorage.write(AppConstants.userIdKey, user.id.toString());
      await secureStorage.write(AppConstants.userRoleKey, user.roleId.toString());

      return Right(user);
    } on UnauthorizedException catch (e) {
      await logout();
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, User>> updateProfile({
    required int userId,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    int? roleId,
    bool? isActive,
  }) async {
    try {
      final userModel = await remoteDataSource.updateProfile(
        userId: userId,
        email: email,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        roleId: roleId,
        isActive: isActive,
      );
      return Right(userModel.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await remoteDataSource.changePassword(
        userId: userId,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      return const Right(null);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      await remoteDataSource.resetPassword(
        email: email,
        newPassword: newPassword,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await secureStorage.deleteAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Ошибка выхода: $e'));
    }
  }
  
  @override
  Future<bool> isAuthenticated() async {
    final token = await secureStorage.read(AppConstants.accessTokenKey);
    return token != null && token.isNotEmpty;
  }
  
  @override
  Future<String?> getAccessToken() async {
    return await secureStorage.read(AppConstants.accessTokenKey);
  }
}










