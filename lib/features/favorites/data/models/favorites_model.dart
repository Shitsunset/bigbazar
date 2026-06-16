import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/favorites.dart';
import 'favorite_item_model.dart';

part 'favorites_model.g.dart';

@JsonSerializable()
class FavoritesModel {
  @JsonKey(name: 'user_id')
  final int userId;
  final List<FavoriteItemModel> items;
  
  FavoritesModel({
    required this.userId,
    this.items = const [],
  });
  
  factory FavoritesModel.fromJson(Map<String, dynamic> json) {
    return FavoritesModel(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => FavoriteItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  
  Map<String, dynamic> toJson() => _$FavoritesModelToJson(this);
  
  Favorites toEntity() {
    return Favorites(
      userId: userId,
      items: items.map((item) => item.toEntity()).toList(),
    );
  }
}
