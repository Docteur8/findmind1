//lib/features/file_manager/presentation/widgets/file_list_tile.dart
import 'package:flutter/material.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/utils/date_utils.dart';

class FileListTile extends StatelessWidget {
  final FileModel file;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const FileListTile({
    super.key,
    required this.file,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: _buildFileIcon(file.type),
        title: Text(file.name, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${TextUtils.countWords(file.content)} mots'),
            Text(
              'Modifié: ${AppDateUtils.formatFileDate(file.lastModified)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildFileIcon(FileType type) {
    IconData icon;
    Color color;

    switch (type) {
      case FileType.text:
        icon = Icons.description;
        color = Colors.blue;
        break;
      case FileType.csv:
        icon = Icons.table_chart;
        color = Colors.green;
        break;
      case FileType.json:
        icon = Icons.code;
        color = Colors.orange;
        break;
      case FileType.docx:
        icon = Icons.article;
        color = Colors.blue;
        break;
      case FileType.pdf:
        icon = Icons.picture_as_pdf;
        color = Colors.red;
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.grey;
    }

    return Icon(icon, color: color);
  }
}
