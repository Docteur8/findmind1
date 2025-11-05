//lib/data/models/file_model.dart
import 'package:file_picker/file_picker.dart';

import '../../core/utils/file_utils.dart';

class FileModel {
  final String id;
  final String name;
  final String path;
  final int size;
  final DateTime lastModified;
  final String content;
  final FileType type;
  
  FileModel({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.lastModified,
    required this.content,
    required this.type,
  });
  
  factory FileModel.fromPlatformFile(PlatformFile platformFile, String content) {
    return FileModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: platformFile.name,
      path: platformFile.path ?? '',
      size: platformFile.size,
      lastModified: DateTime.now(),
      content: content,
      type: _getFileType(platformFile.name),
    );
  }
  
  static FileType _getFileType(String fileName) {
    final ext = FileUtils.getFileExtension(fileName);
    switch (ext) {
      case 'txt': return FileType.text;
      case 'csv': return FileType.csv;
      case 'json': return FileType.json;
      case 'docx': return FileType.docx;
      case 'pdf': return FileType.pdf;
      default: return FileType.other;
    }
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'size': size,
      'lastModified': lastModified.toIso8601String(),
      'content': content,
      'type': type.toString(),
    };
  }
  
  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      size: json['size'],
      lastModified: DateTime.parse(json['lastModified']),
      content: json['content'],
      type: FileType.values.firstWhere((e) => e.toString() == json['type']),
    );
  }
}

enum FileType {
  text, csv, json, docx, pdf, other
}