import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/pickup_point.dart';
import '../../domain/repositories/pickup_point_repository.dart';
import '../datasources/pickup_point_remote_data_source.dart';

class PickupPointRepositoryImpl implements PickupPointRepository {
  final PickupPointRemoteDataSource remoteDataSource;
  
  PickupPointRepositoryImpl(this.remoteDataSource);
  
  @override
  Future<Either<Failure, List<PickupPoint>>> getPickupPoints({
    int skip = 0,
    int limit = 100,
    String? city,
    bool? isActive,
  }) async {
    try {
      final pickupPoints = await remoteDataSource.getPickupPoints(
        skip: skip,
        limit: limit,
        city: city,
        isActive: isActive,
      );
      return Right(pickupPoints.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения пунктов выдачи: $e'));
    }
  }
  
  @override
  Future<Either<Failure, PickupPoint>> getPickupPointById(int pickupPointId) async {
    try {
      final pickupPoint = await remoteDataSource.getPickupPointById(pickupPointId);
      return Right(pickupPoint.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения пункта выдачи: $e'));
    }
  }
  
  @override
  Future<Either<Failure, List<PickupPoint>>> getUserPickupPoints(int userId) async {
    try {
      final pickupPoints = await remoteDataSource.getUserPickupPoints(userId);
      return Right(pickupPoints.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Ошибка получения пунктов выдачи: $e'));
    }
  }
}










