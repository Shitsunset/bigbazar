import 'package:equatable/equatable.dart';

class PickupPoint extends Equatable {
  final int id;
  final String name;
  final String address;
  final String city;
  final String? postalCode;
  final String? phone;
  final Map<String, String>? workingHours;
  final bool isActive;
  final DateTime? createdAt;
  
  const PickupPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.postalCode,
    this.phone,
    this.workingHours,
    required this.isActive,
    this.createdAt,
  });
  
  String get fullAddress => '$city, $address';
  
  @override
  List<Object?> get props => [
    id,
    name,
    address,
    city,
    postalCode,
    phone,
    workingHours,
    isActive,
    createdAt,
  ];
}










