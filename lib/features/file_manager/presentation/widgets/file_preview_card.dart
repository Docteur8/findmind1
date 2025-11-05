//lib/features/file_manager/presentation/widgets/file_preview_card.dart
import 'package:flutter/material.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/utils/text_utils.dart';

class FilePreviewCard extends StatelessWidget {
  final FileModel file;

  const FilePreviewCard({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildFileIcon(file.type),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    file.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Taille: ${TextUtils.formatFileSize(file.size)}'),
            Text('Mots: ${TextUtils.countWords(file.content)}'),
            const SizedBox(height: 16),
            const Text(
              'Aperçu:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                TextUtils.truncateWithEllipsis(file.content, 200),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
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
