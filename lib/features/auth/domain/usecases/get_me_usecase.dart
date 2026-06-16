import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetMeUseCase {
  final AuthRepository repository;
  
  GetMeUseCase(this.repository);
  
  Future<Either<Failure, User>> call() async {
    return await repository.getMe();
  }
}










