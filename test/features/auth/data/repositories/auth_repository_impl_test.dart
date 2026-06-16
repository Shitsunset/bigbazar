import 'package:bigbazar/core/constants/app_constants.dart';
import 'package:bigbazar/core/errors/exceptions.dart';
import 'package:bigbazar/core/errors/failures.dart';
import 'package:bigbazar/core/storage/secure_storage.dart';
import 'package:bigbazar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:bigbazar/features/auth/data/models/auth_response_model.dart';
import 'package:bigbazar/features/auth/data/models/user_model.dart';
import 'package:bigbazar/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockSecureStorage mockSecureStorage;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockSecureStorage = MockSecureStorage();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      secureStorage: mockSecureStorage,
    );
  });

  group('login', () {
    const tEmail = 'test@example.com';
    const tPassword = 'password123';
    final tUserModel = UserModel(
      id: 1,
      email: tEmail,
      firstName: 'Test',
      lastName: 'User',
      roleId: 3,
      isActive: true,
    );
    final tAuthResponseModel = AuthResponseModel(
      accessToken: 'test_token',
      tokenType: 'Bearer',
      user: tUserModel,
    );

    test('should return AuthResponse when login is successful', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => tAuthResponseModel);
      
      when(() => mockSecureStorage.write(any(), any()))
          .thenAnswer((_) async => {});

      // act
      final result = await repository.login(
        email: tEmail,
        password: tPassword,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (authResponse) {
          expect(authResponse.accessToken, 'test_token');
          expect(authResponse.user.email, tEmail);
        },
      );
      
      verify(() => mockSecureStorage.write(
        AppConstants.accessTokenKey,
        'test_token',
      )).called(1);
    });

    test('should return UnauthorizedFailure when credentials are invalid', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(UnauthorizedException('Invalid credentials'));

      // act
      final result = await repository.login(
        email: tEmail,
        password: tPassword,
      );

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<UnauthorizedFailure>());
          expect(failure.message, 'Invalid credentials');
        },
        (authResponse) => fail('Should not return auth response'),
      );
    });

    test('should return NetworkFailure when there is no internet connection', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(NetworkException('No internet connection'));

      // act
      final result = await repository.login(
        email: tEmail,
        password: tPassword,
      );

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
        },
        (authResponse) => fail('Should not return auth response'),
      );
    });
  });

  group('isAuthenticated', () {
    test('should return true when access token exists', () async {
      // arrange
      when(() => mockSecureStorage.read(AppConstants.accessTokenKey))
          .thenAnswer((_) async => 'some_token');

      // act
      final result = await repository.isAuthenticated();

      // assert
      expect(result, true);
    });

    test('should return false when access token does not exist', () async {
      // arrange
      when(() => mockSecureStorage.read(AppConstants.accessTokenKey))
          .thenAnswer((_) async => null);

      // act
      final result = await repository.isAuthenticated();

      // assert
      expect(result, false);
    });
  });
}










