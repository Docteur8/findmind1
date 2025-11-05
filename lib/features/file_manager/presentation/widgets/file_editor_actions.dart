//lib/features/file_manager/presentation/widgets/file_editor_actions.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/utils/text_utils.dart';
import '../../providers/file_provider.dart';
import '../../../export/providers/export_provider.dart';
import '../screens/file_editor_screen.dart';

/// Classe qui regroupe toutes les actions logiques liées à l’éditeur de fichiers.
/// Elle sépare les fonctionnalités (logique métier) de la présentation (UI).
class FileEditorActions {
  final BuildContext context;
  final FileModel file;
  final TextEditingController textController;

  FileEditorActions({
    required this.context,
    required this.file,
    required this.textController,
  });

  // ===========================================================
  // ===============   MÉTHODES PRINCIPALES   ==================
  // ===========================================================

  /// Sauvegarde le fichier en mémoire via le provider.
  Future<void> saveFile() async {
    try {
      final provider = context.read<FileProvider>();
      provider.updateFileContent(file.id, textController.text);
      _showSnackBar('Fichier sauvegardé');
    } catch (e) {
      _showSnackBar('Erreur de sauvegarde : $e', isError: true);
    }
  }

  /// Exporte le contenu du fichier dans différents formats (txt, pdf, json)
  Future<void> exportFile() async {
    final exportProvider = Provider.of<ExportProvider>(context, listen: false);
    final content = textController.text.trim();
    final fileName = file.name;

    if (content.isEmpty) {
      _showSnackBar('Le fichier est vide');
      return;
    }

    // Dialogue de choix du format
    final format = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choisir le format d’export'),
        children: [
          _buildExportOption(context, 'TXT', 'txt'),
          _buildExportOption(context, 'PDF', 'pdf'),
          _buildExportOption(context, 'JSON', 'json'),
        ],
      ),
    );

    if (format == null) return;
    _showSnackBar('Exportation en cours...');

    try {
      switch (format) {
        case 'txt':
          await exportProvider.exportAsTxt(content, fileName);
          break;
        case 'pdf':
          await exportProvider.exportAsPdf(content, fileName, title: fileName);
          break;
        case 'json':
          await exportProvider.exportAsJson(content, fileName);
          break;
      }
      _showSnackBar('Fichier exporté avec succès');
    } catch (e) {
      _showSnackBar('Erreur lors de l’export : $e', isError: true);
    }
  }

  /// Affiche le dialogue contenant les statistiques du document.
  void showWordCountDialog() {
    final text = textController.text;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Statistiques du document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow('Mots', TextUtils.countWords(text).toString()),
            _buildStatRow('Caractères', text.length.toString()),
            _buildStatRow('Lignes', TextUtils.countLines(text).toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  /// Gère les actions du menu contextuel
  /// Gère les actions du menu contextuel
  void handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'wordCount':
        showWordCountDialog();
        break;
      case 'find':
        _showFindDialog();
        break;
      case 'replace':
        _showReplaceDialog();
        break;
      case 'export':
        exportFile();
        break;
    }
  }

  /// Gère la sortie de l’écran en cas de modifications non sauvegardées
  Future<bool> handleExit(BuildContext context, bool hasUnsavedChanges) async {
    if (!hasUnsavedChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifications non sauvegardées'),
        content: const Text('Voulez-vous sauvegarder avant de quitter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ne pas sauvegarder'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await saveFile();
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ===========================================================
  // ===============   ÉLÉMENTS D’INTERFACE   ==================
  // ===========================================================

  /// Construit la barre d'informations en bas de l'écran
  Widget buildInfoBar(BuildContext context) {
    final text = textController.text;
    final words = TextUtils.countWords(text);
    final chars = text.length;
    final lines = TextUtils.countLines(text);

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          _buildInfoItem('Mots', words.toString()),
          const VerticalDivider(),
          _buildInfoItem('Caractères', chars.toString()),
          const VerticalDivider(),
          _buildInfoItem('Lignes', lines.toString()),
        ],
      ),
    );
  }

  /// Construit les éléments du menu contextuel de l’éditeur
  List<PopupMenuEntry<EditorAction>> buildMenuItems() {
    return const [
      PopupMenuItem(
        value: EditorAction.wordCount,
        child: Row(
          children: [
            Icon(Icons.text_fields),
            SizedBox(width: 8),
            Text('Nombre de mots'),
          ],
        ),
      ),
      PopupMenuItem(
        value: EditorAction.find,
        child: Row(
          children: [
            Icon(Icons.search),
            SizedBox(width: 8),
            Text('Rechercher'),
          ],
        ),
      ),
      PopupMenuItem(
        value: EditorAction.replace,
        child: Row(
          children: [
            Icon(Icons.find_replace),
            SizedBox(width: 8),
            Text('Remplacer'),
          ],
        ),
      ),
      PopupMenuItem(
        value: EditorAction.export,
        child: Row(
          children: [
            Icon(Icons.download),
            SizedBox(width: 8),
            Text('Exporter'),
          ],
        ),
      ),
    ];
  }

  // ===========================================================
  // ===============   FONCTIONS INTERNES   ====================
  // ===========================================================

  /// Recherche un texte dans le document
  void _findText(String query) {
    final text = textController.text.toLowerCase();
    final searchQuery = query.toLowerCase();
    final index = text.indexOf(searchQuery);

    if (index != -1) {
      textController.selection = TextSelection(
        baseOffset: index,
        extentOffset: index + query.length,
      );
      _showSnackBar('Texte trouvé');
    } else {
      _showSnackBar('Texte non trouvé', isError: true);
    }
  }

  /// Affiche une boîte de dialogue pour rechercher du texte
  void _showFindDialog() {
    final searchController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher'),
        content: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            labelText: 'Rechercher',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              final query = searchController.text;
              if (query.isNotEmpty) {
                _findText(query);
              }
              Navigator.pop(context);
            },
            child: const Text('Rechercher'),
          ),
        ],
      ),
    );
  }

  /// Affiche une boîte de dialogue pour remplacer du texte
  void _showReplaceDialog() {
    final findController = TextEditingController();
    final replaceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher et remplacer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: findController,
              decoration: const InputDecoration(
                labelText: 'Rechercher',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: replaceController,
              decoration: const InputDecoration(
                labelText: 'Remplacer par',
                prefixIcon: Icon(Icons.find_replace),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _replaceAll(findController.text, replaceController.text);
              Navigator.pop(context);
            },
            child: const Text('Remplacer tout'),
          ),
        ],
      ),
    );
  }

  /// Remplace tout le texte trouvé par un autre
  void _replaceAll(String find, String replace) {
    if (find.isEmpty) return;

    final newText = textController.text.replaceAll(find, replace);
    textController.text = newText;
    _showSnackBar('Texte remplacé');
  }

  /// Construit un élément d'information (mot, caractère, ligne)
  Widget _buildInfoItem(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  /// Construit une option pour la boîte de dialogue d’export
  Widget _buildExportOption(BuildContext context, String label, String value) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, value),
      child: Text(label),
    );
  }

  /// Construit une ligne pour les statistiques
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// Affiche une notification à l’écran
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
      ),
    );
  }
}
/// Enum qui représente les différentes actions possibles dans l’éditeur
enum EditorAction {
  wordCount,
  find,
  replace,
  export,
}

