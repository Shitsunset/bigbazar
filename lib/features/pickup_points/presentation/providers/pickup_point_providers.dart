import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/pickup_point_remote_data_source.dart';
import '../../data/repositories/pickup_point_repository_impl.dart';
import '../../domain/entities/pickup_point.dart';
import '../../domain/repositories/pickup_point_repository.dart';

// Data sources
final pickupPointRemoteDataSourceProvider = Provider<PickupPointRemoteDataSource>((ref) {
  return PickupPointRemoteDataSourceImpl(ref.watch(dioProvider));
});

// Repository
final pickupPointRepositoryProvider = Provider<PickupPointRepository>((ref) {
  return PickupPointRepositoryImpl(ref.watch(pickupPointRemoteDataSourceProvider));
});

// Pickup points provider
final pickupPointsProvider = FutureProvider<List<PickupPoint>>((ref) async {
  final result = await ref.read(pickupPointRepositoryProvider).getPickupPoints(
    isActive: true,
  );
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (pickupPoints) => pickupPoints,
  );
});










