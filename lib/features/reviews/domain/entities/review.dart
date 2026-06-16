import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final int id;
  final int productId;
  final int userId;
  final int rating;
  final String? comment;
  final String? userName;
  final DateTime? createdAt;
  
  const Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.comment,
    this.userName,
    this.createdAt,
  });
  
  @override
  List<Object?> get props => [id, productId, userId, rating, comment, userName, createdAt];
}










