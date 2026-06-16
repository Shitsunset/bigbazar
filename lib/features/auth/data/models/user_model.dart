import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int id;
  final String email;
  @JsonKey(
    name: 'phone',
    fromJson: _phoneFromJson,
    toJson: _phoneToJson,
  )
  final String? phone;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'role_id')
  final int roleId;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'create_date')
  final DateTime? createDate;
  final String? color;
  
  UserModel({
    required this.id,
    required this.email,
    this.phone,
    required this.firstName,
    required this.lastName,
    required this.roleId,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.createDate,
    this.color,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
  
  User toEntity() {
    return User(
      id: id,
      email: email,
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      roleId: roleId,
      isActive: isActive,
      color: color,
      createdAt: createdAt ?? createDate,
      updatedAt: updatedAt,
    );
  }
  
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      phone: user.phone,
      firstName: user.firstName,
      lastName: user.lastName,
      roleId: user.roleId,
      isActive: user.isActive,
      color: user.color,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }
  
  // Кастомный конвертер для phone: может быть int или String
  static String? _phoneFromJson(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is num) return value.toString();
    return null;
  }
  
  static String? _phoneToJson(String? phone) => phone;
}

