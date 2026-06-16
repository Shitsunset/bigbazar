import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_response.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;
  
  RegisterUseCase(this.repository);
  
  Future<Either<Failure, AuthResponse>> call({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    int roleId = 3,
  }) async {
    return await repository.register(
      email: email,
      phone: phone,
      password: password,
      firstName: firstName,
      lastName: lastName,
      roleId: roleId,
    );
  }
}










