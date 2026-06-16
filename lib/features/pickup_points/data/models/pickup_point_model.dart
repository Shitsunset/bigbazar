import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/pickup_point.dart';

part 'pickup_point_model.g.dart';

@JsonSerializable()
class PickupPointModel {
  final int id;
  final String name;
  final String address;
  final String city;
  @JsonKey(name: 'postal_code')
  final String? postalCode;
  final String? phone;
  @JsonKey(name: 'working_hours')
  final Map<String, String>? workingHours;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'create_date')
  final DateTime? createDate;
  
  PickupPointModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.postalCode,
    this.phone,
    this.workingHours,
    required this.isActive,
    this.createdAt,
    this.createDate,
  });
  
  factory PickupPointModel.fromJson(Map<String, dynamic> json) =>
      _$PickupPointModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$PickupPointModelToJson(this);
  
  PickupPoint toEntity() {
    return PickupPoint(
      id: id,
      name: name,
      address: address,
      city: city,
      postalCode: postalCode,
      phone: phone,
      workingHours: workingHours,
      isActive: isActive,
      createdAt: createdAt ?? createDate,
    );
  }
}

