import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/pickup_point.dart';

abstract class PickupPointRepository {
  Future<Either<Failure, List<PickupPoint>>> getPickupPoints({
    int skip = 0,
    int limit = 100,
    String? city,
    bool? isActive,
  });
  
  Future<Either<Failure, PickupPoint>> getPickupPointById(int pickupPointId);
  
  Future<Either<Failure, List<PickupPoint>>> getUserPickupPoints(int userId);
}










