import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/review.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel {
  final int id;
  @JsonKey(name: 'product_id')
  final int productId;
  @JsonKey(name: 'user_id')
  final int userId;
  final int rating;
  final String? comment;
  @JsonKey(name: 'username')
  final String? userName;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.comment,
    this.userName,
    this.createdAt,
  });
  
  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);
  
  Review toEntity() {
    return Review(
      id: id,
      productId: productId,
      userId: userId,
      rating: rating,
      comment: comment,
      userName: userName,
      createdAt: createdAt,
    );
  }
}

