import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/category.dart';

part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel {
  final int id;
  final String name;
  @JsonKey(name: 'parent_id')
  final int? parentId;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  
  CategoryModel({
    required this.id,
    required this.name,
    this.parentId,
    this.isActive = true,
    this.createdAt,
  });
  
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    try {
      return CategoryModel(
        id: json['id'] as int,
        name: json['name'] as String,
        parentId: json['parent_id'] as int?,
        isActive: json['is_active'] as bool? ?? true,
        createdAt: json['created_at'] as String?,
      );
    } catch (e) {
      print('ERROR parsing Category: $e, data: $json');
      rethrow;
    }
  }
  
  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
  
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      parentId: parentId,
      isActive: isActive,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) : null,
    );
  }
}
