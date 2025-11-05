// lib/features/file_manager/presentation/widgets/file_import_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/file_provider.dart';

class FileImportButton extends StatelessWidget {
  const FileImportButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.add),
        label: const Text('Importer un fichier'),
        onPressed: () => _importFile(context),
      ),
    );
  }

  void _importFile(BuildContext context) {
    final provider = context.read<FileProvider>();
    provider.importFile();
  }
}
