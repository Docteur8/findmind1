//lib/domain/entities/file_entity.dart
import '../../data/models/file_model.dart';

class FileEntity {
  final String id;
  final String name;
  final String content;
  final FileType type;
  final DateTime lastModified;
  
  const FileEntity({
    required this.id,
    required this.name,
    required this.content,
    required this.type,
    required this.lastModified,
  });
}