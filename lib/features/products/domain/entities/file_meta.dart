import 'package:equatable/equatable.dart';

class FileMeta extends Equatable {
  final int id;
  final String url;
  final bool isMain;
  final String? name;
  final String? extension;
  
  const FileMeta({
    required this.id,
    required this.url,
    required this.isMain,
    this.name,
    this.extension,
  });
  
  @override
  List<Object?> get props => [id, url, isMain, name, extension];
}










