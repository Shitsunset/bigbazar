import 'package:json_annotation/json_annotation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/file_meta.dart';

part 'file_meta_model.g.dart';

@JsonSerializable()
class FileMetaModel {
  final int? id;
  @JsonKey(name: 'product_id')
  final int? productId;
  @JsonKey(name: 'file_id')
  final int? fileId;
  @JsonKey(name: 'product_file_id')
  final int? productFileId;
  final String url;
  @JsonKey(name: 'is_main')
  final bool? isMain;
  final String? name;
  final String? extension;
  final String? guid;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  
  FileMetaModel({
    this.id,
    this.productId,
    this.fileId,
    this.productFileId,
    required this.url,
    this.isMain,
    this.name,
    this.extension,
    this.guid,
    this.createdAt,
  });
  
  factory FileMetaModel.fromJson(Map<String, dynamic> json) {
    try {
      return FileMetaModel(
        id: json['id'] as int?,
        productId: json['product_id'] as int?,
        fileId: json['file_id'] as int?,
        productFileId: json['product_file_id'] as int?,
        url: json['url'] as String,
        isMain: json['is_main'] as bool?,
        name: json['name'] as String?,
        extension: json['extension'] as String?,
        guid: json['guid'] as String?,
        createdAt: json['created_at'] as String?,
      );
    } catch (e) {
      print('ERROR parsing FileMeta: $e, data: $json');
      rethrow;
    }
  }
  
  Map<String, dynamic> toJson() => _$FileMetaModelToJson(this);
  
  FileMeta toEntity() {
    // Формируем полный URL для файла
    // Файлы доступны через /api/ prefix
    String fullUrl = url;
    if (!url.startsWith('http')) {
      final path = url.startsWith('/') ? url.substring(1) : url;
      // Публичные файлы с бэка часто идут как /share/... — не подмешиваем /api дважды
      if (path.startsWith('share/')) {
        fullUrl = '${ApiConstants.publicOrigin}/$path';
      } else {
        fullUrl = '${ApiConstants.filesBaseUrl}$path';
      }
    }
    
    return FileMeta(
      id: id ?? fileId ?? productFileId ?? 0,
      url: fullUrl,
      isMain: isMain ?? false,
      name: name,
      extension: extension,
    );
  }
}
