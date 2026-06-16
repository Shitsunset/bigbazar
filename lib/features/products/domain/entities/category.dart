import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final String name;
  final int? parentId;
  final bool isActive;
  final DateTime? createdAt;
  
  const Category({
    required this.id,
    required this.name,
    this.parentId,
    required this.isActive,
    this.createdAt,
  });
  
  @override
  List<Object?> get props => [id, name, parentId, isActive, createdAt];
}










