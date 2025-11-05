// lib/features/file_manager/presentation/screens/file_creator_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/file_model.dart';
import '../../providers/file_provider.dart';
import '../../../../core/utils/text_utils.dart';

/// 📝 Écran de création de nouveaux fichiers (type Word)
class FileCreatorScreen extends StatefulWidget {
  const FileCreatorScreen({super.key});

  @override
  State<FileCreatorScreen> createState() => _FileCreatorScreenState();
}

class _FileCreatorScreenState extends State<FileCreatorScreen> {
  final _fileNameController = TextEditingController();
  final _contentController = TextEditingController();
  final _focusNode = FocusNode();

  // Options de formatage
  FileType _selectedFileType = FileType.text;
  bool _isBold = false;
  bool _isItalic = false;
  double _fontSize = 14.0;
  TextAlign _textAlign = TextAlign.left;

  // État
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  // Templates prédéfinis
  final Map<String, String> _templates = {
    'Vide': '',
    'Note':
        '''📝 Note du ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}

Sujet : 

Contenu :
''',
    'Compte-rendu':
        '''📋 Compte-rendu de réunion

Date : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}
Participants : 

Ordre du jour :
1. 
2. 
3. 

Décisions :
- 

Actions :
- 
''',
    'Todo Liste':
        '''✅ Liste de tâches

Date : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}

À faire :
☐ 
☐ 
☐ 

En cours :
⏳ 

Terminé :
✓ 
''',
    'Journal':
        '''📔 Journal - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}

Météo du jour : ☀️ ⛅ ☁️ 🌧️

Pensées :


Événements marquants :


Gratitude :
- 
''',
    'Article': '''# Titre de l'article

> Sous-titre ou citation

## Introduction

Lorem ipsum dolor sit amet...

## Développement

### Partie 1

### Partie 2

## Conclusion
''',
  };

  @override
  void initState() {
    super.initState();
    _contentController.addListener(_onContentChanged);
    _fileNameController.text =
        'Nouveau_Document_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    _contentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    if (!_hasUnsavedChanges) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Créer un fichier'),
              if (_hasUnsavedChanges)
                const Text(
                  'Non sauvegardé',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
            ],
          ),
          actions: [
            // Sélection template
            IconButton(
              icon: const Icon(Icons.insert_drive_file),
              tooltip: 'Charger un template',
              onPressed: _showTemplateDialog,
            ),
            // Sauvegarder
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Icon(
                      Icons.save,
                      color: _hasUnsavedChanges ? Colors.orange : Colors.white,
                    ),
              tooltip: 'Sauvegarder',
              onPressed: _hasUnsavedChanges && !_isSaving ? _saveFile : null,
            ),
          ],
        ),
        body: Column(
          children: [
            // Configuration du fichier
            _buildFileConfigCard(),

            // Barre d'outils
            _buildToolbar(),

            // Zone d'édition
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _contentController,
                  focusNode: _focusNode,
                  maxLines: null,
                  expands: true,
                  style: TextStyle(
                    fontSize: _fontSize,
                    fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
                    fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
                  ),
                  textAlign: _textAlign,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Commencez à écrire...',
                  ),
                ),
              ),
            ),

            // Barre d'informations
            _buildInfoBar(),
          ],
        ),
        floatingActionButton: _hasUnsavedChanges
            ? FloatingActionButton.extended(
                onPressed: _saveFile,
                icon: const Icon(Icons.save),
                label: const Text('Sauvegarder'),
              )
            : null,
      ),
    );
  }

  /// Configuration du fichier
  Widget _buildFileConfigCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Nom du fichier
            TextField(
              controller: _fileNameController,
              decoration: InputDecoration(
                labelText: 'Nom du fichier',
                prefixIcon: const Icon(Icons.title),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: '.${_getFileExtension()}',
              ),
            ),

            const SizedBox(height: 16),

            // Type de fichier
            DropdownButtonFormField<FileType>(
              initialValue: _selectedFileType,
              decoration: InputDecoration(
                labelText: 'Type de fichier',
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: FileType.text,
                  child: Text('Texte (.txt)'),
                ),
                DropdownMenuItem(
                  value: FileType.json,
                  child: Text('JSON (.json)'),
                ),
                DropdownMenuItem(
                  value: FileType.csv,
                  child: Text('CSV (.csv)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedFileType = value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Barre d'outils
  Widget _buildToolbar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          // Gras
          IconButton(
            icon: const Icon(Icons.format_bold),
            color: _isBold ? Theme.of(context).colorScheme.primary : null,
            onPressed: () => setState(() => _isBold = !_isBold),
          ),
          // Italique
          IconButton(
            icon: const Icon(Icons.format_italic),
            color: _isItalic ? Theme.of(context).colorScheme.primary : null,
            onPressed: () => setState(() => _isItalic = !_isItalic),
          ),
          const VerticalDivider(),
          // Alignements
          IconButton(
            icon: const Icon(Icons.format_align_left),
            color: _textAlign == TextAlign.left
                ? Theme.of(context).colorScheme.primary
                : null,
            onPressed: () => setState(() => _textAlign = TextAlign.left),
          ),
          IconButton(
            icon: const Icon(Icons.format_align_center),
            color: _textAlign == TextAlign.center
                ? Theme.of(context).colorScheme.primary
                : null,
            onPressed: () => setState(() => _textAlign = TextAlign.center),
          ),
          IconButton(
            icon: const Icon(Icons.format_align_right),
            color: _textAlign == TextAlign.right
                ? Theme.of(context).colorScheme.primary
                : null,
            onPressed: () => setState(() => _textAlign = TextAlign.right),
          ),
          const VerticalDivider(),
          // Taille police
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: _fontSize > 10
                ? () => setState(() => _fontSize -= 2)
                : null,
          ),
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${_fontSize.toInt()}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: _fontSize < 30
                ? () => setState(() => _fontSize += 2)
                : null,
          ),
        ],
      ),
    );
  }

  /// Barre d'informations
  Widget _buildInfoBar() {
    final text = _contentController.text;
    final words = TextUtils.countWords(text);
    final chars = text.length;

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
          const Spacer(),
          if (_hasUnsavedChanges)
            const Icon(Icons.circle, size: 8, color: Colors.orange),
        ],
      ),
    );
  }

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

  /// Dialogue de sélection de template
  void _showTemplateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir un template'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: _templates.keys.map((templateName) {
              return ListTile(
                leading: const Icon(Icons.description),
                title: Text(templateName),
                onTap: () {
                  setState(() {
                    _contentController.text = _templates[templateName]!;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// Sauvegarde le fichier
  Future<void> _saveFile() async {
    final fileName = _fileNameController.text.trim();
    final content = _contentController.text.trim();

    if (fileName.isEmpty) {
      _showSnackBar('Veuillez entrer un nom de fichier', isError: true);
      return;
    }

    if (content.isEmpty) {
      _showSnackBar('Le contenu ne peut pas être vide', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final provider = context.read<FileProvider>();

      // Créer le modèle de fichier
      final file = FileModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '$fileName.${_getFileExtension()}',
        path: '',
        size: content.length,
        lastModified: DateTime.now(),
        content: content,
        type: _selectedFileType,
      );

      // Ajouter à la liste des fichiers
      provider.addFile(file);

      setState(() {
        _hasUnsavedChanges = false;
        _isSaving = false;
      });

      _showSnackBar('Fichier créé avec succès', isSuccess: true);

      // ✅ CORRECTION : Retour immédiat à l'écran précédent
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar('Erreur lors de la création: $e', isError: true);
    }
  }

  /// Gestion de la sortie
  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;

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
              await _saveFile();
              if (mounted) Navigator.pop(context, true);
            },
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  String _getFileExtension() {
    switch (_selectedFileType) {
      case FileType.text:
        return 'txt';
      case FileType.json:
        return 'json';
      case FileType.csv:
        return 'csv';
      default:
        return 'txt';
    }
  }

  void _showSnackBar(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red
            : isSuccess
            ? Colors.green
            : null,
      ),
    );
  }
}
