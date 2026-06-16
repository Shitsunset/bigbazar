import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String email;
  final String? phone;
  final String firstName;
  final String lastName;
  final int roleId;
  final bool isActive;
  final String? color;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const User({
    required this.id,
    required this.email,
    this.phone,
    required this.firstName,
    required this.lastName,
    required this.roleId,
    required this.isActive,
    this.color,
    this.createdAt,
    this.updatedAt,
  });
  
  bool get isAdmin => roleId == 1;
  bool get isSeller => roleId == 2;
  bool get isCustomer => roleId == 3;
  
  String get fullName => '$firstName $lastName';
  
  @override
  List<Object?> get props => [
    id,
    email,
    phone,
    firstName,
    lastName,
    roleId,
    isActive,
    color,
    createdAt,
    updatedAt,
  ];
}

