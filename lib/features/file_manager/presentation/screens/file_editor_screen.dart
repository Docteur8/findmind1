import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../shared/widgets/color_picker_dialog.dart';
import '../../../export/providers/export_provider.dart';
import '../widgets/file_editor_actions.dart';
import '../widgets/file_editor_toolbar.dart';

/// Écran principal d'édition de fichiers avec fonctionnalités Word-like
class FileEditorScreen extends StatefulWidget {
  final FileModel file;

  const FileEditorScreen({super.key, required this.file});

  @override
  State<FileEditorScreen> createState() => _FileEditorScreenState();
}

class _FileEditorScreenState extends State<FileEditorScreen> {
  late TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();
  late FileEditorActions _actions;

  // États de style du texte
  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;
  bool _isStrikethrough = false;
  double _fontSize = 14.0;
  TextAlign _textAlign = TextAlign.left;
  Color _textColor = Colors.black;
  Color _backgroundColor = Colors.transparent;
  bool _hasUnsavedChanges = false;

  // Historique Undo/Redo
  final List<String> _history = [];
  int _historyIndex = -1;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.file.content);
    _actions = FileEditorActions(
      file: widget.file,
      textController: _textController,
      context: context,
    );

    _saveToHistory();

    _textController.addListener(() {
      if (!_hasUnsavedChanges) {
        setState(() {
          _hasUnsavedChanges = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Sauvegarde le texte dans l'historique pour Undo/Redo
  void _saveToHistory() {
    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }

    _history.add(_textController.text);
    _historyIndex = _history.length - 1;

    if (_history.length > 50) {
      _history.removeAt(0);
      _historyIndex--;
    }
  }

  /// Annuler dernière modification
  void _undo() {
    if (_historyIndex > 0) {
      _historyIndex--;
      _textController.text = _history[_historyIndex];
      _textController.selection = TextSelection.collapsed(
        offset: _textController.text.length,
      );
    }
  }

  /// Rétablir modification annulée
  void _redo() {
    if (_historyIndex < _history.length - 1) {
      _historyIndex++;
      _textController.text = _history[_historyIndex];
      _textController.selection = TextSelection.collapsed(
        offset: _textController.text.length,
      );
    }
  }

  /// Style texte actuel
  TextStyle get _currentTextStyle {
    return TextStyle(
      fontSize: _fontSize,
      fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
      fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: TextDecoration.combine([
        if (_isUnderline) TextDecoration.underline,
        if (_isStrikethrough) TextDecoration.lineThrough,
      ]),
      color: _textColor,
      backgroundColor: _backgroundColor,
    );
  }

  /// Sélecteur de couleur texte
  void _showTextColorPicker() {
    showDialog(
      context: context,
      builder: (context) => ColorPickerDialog(
        initialColor: _textColor,
        onColorSelected: (color) {
          setState(() {
            _textColor = color;
          });
        },
      ),
    );
  }

  /// Sélecteur de couleur fond
  void _showBackgroundColorPicker() {
    showDialog(
      context: context,
      builder: (context) => ColorPickerDialog(
        initialColor: _backgroundColor,
        onColorSelected: (color) {
          setState(() {
            _backgroundColor = color;
          });
        },
      ),
    );
  }

  /// Exporter le document en PDF avec les styles actuels
  Future<void> _exportToPdf() async {
    try {
      final exportProvider = context.read<ExportProvider>();
      final content = _textController.text;
      final fileName = '${widget.file.name}.pdf';

      final pdfStyles = {
        'fontSize': _fontSize,
        'isBold': _isBold,
        'isItalic': _isItalic,
        'isUnderline': _isUnderline,
        'textColor': _textColor.toARGB32(), // Conversion correcte
        'backgroundColor': _backgroundColor.toARGB32(),
        'textAlign': _textAlign.name, // format plus clair pour PDF
      };

      await exportProvider.exportAsPdf(
        content,
        fileName,
        title: widget.file.name,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document exporté en PDF avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de l'export PDF: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Insertion de la date/heure
  void _insertDateTime() {
    final now = DateTime.now();
    final formattedDate =
        '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';
    _textController.text += ' $formattedDate';
    _saveToHistory();
  }

  /// Recherche et remplacement de texte
  void _showFindReplaceDialog() {
    final findController = TextEditingController();
    final replaceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher et Remplacer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: findController,
              decoration: const InputDecoration(
                labelText: 'Rechercher',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: replaceController,
              decoration: const InputDecoration(
                labelText: 'Remplacer par',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              final findText = findController.text;
              final replaceText = replaceController.text;
              if (findText.isNotEmpty) {
                final newText = _textController.text.replaceAll(
                  findText,
                  replaceText,
                );
                _textController.text = newText;
                _saveToHistory();
              }
              Navigator.pop(context);
            },
            child: const Text('Remplacer tout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _actions.handleExit(context, _hasUnsavedChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.file.name),
              if (_hasUnsavedChanges)
                const Text(
                  'Non sauvegardé',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.undo),
              tooltip: 'Annuler',
              onPressed: _historyIndex > 0 ? _undo : null,
            ),
            IconButton(
              icon: const Icon(Icons.redo),
              tooltip: 'Rétablir',
              onPressed: _historyIndex < _history.length - 1 ? _redo : null,
            ),
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Rechercher',
              onPressed: _showFindReplaceDialog,
            ),
            IconButton(
              icon: const Icon(Icons.access_time),
              tooltip: 'Insérer date/heure',
              onPressed: _insertDateTime,
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: 'Exporter en PDF',
              onPressed: _exportToPdf,
            ),
            IconButton(
              icon: _hasUnsavedChanges
                  ? const Icon(Icons.save, color: Colors.orange)
                  : const Icon(Icons.save),
              tooltip: 'Sauvegarder',
              onPressed: () async {
                await _actions.saveFile();
                setState(() => _hasUnsavedChanges = false);
              },
            ),
            PopupMenuButton<EditorAction>(
              onSelected: (action) =>
                  _actions.handleMenuAction(context, action.toString()),
              itemBuilder: (context) => _actions.buildMenuItems(),
            ),
          ],
        ),
        body: Column(
          children: [
            FileEditorToolbar(
              isBold: _isBold,
              isItalic: _isItalic,
              isUnderline: _isUnderline,
              isStrikethrough: _isStrikethrough,
              fontSize: _fontSize,
              textAlign: _textAlign,
              textColor: _textColor,
              backgroundColor: _backgroundColor,
              onBoldChanged: (value) => setState(() => _isBold = value),
              onItalicChanged: (value) => setState(() => _isItalic = value),
              onUnderlineChanged: (value) =>
                  setState(() => _isUnderline = value),
              onStrikethroughChanged: (value) =>
                  setState(() => _isStrikethrough = value),
              onFontSizeChanged: (value) => setState(() => _fontSize = value),
              onTextAlignChanged: (value) => setState(() => _textAlign = value),
              onTextColorChanged: _showTextColorPicker,
              onBackgroundColorChanged: _showBackgroundColorPicker,
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade50,
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  maxLines: null,
                  expands: true,
                  style: _currentTextStyle,
                  textAlign: _textAlign,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Commencez à écrire votre document...',
                    contentPadding: EdgeInsets.all(8),
                  ),
                ),
              ),
            ),
            _buildInfoBar(),
          ],
        ),
        floatingActionButton: _hasUnsavedChanges
            ? FloatingActionButton.extended(
                onPressed: () async {
                  await _actions.saveFile();
                  setState(() => _hasUnsavedChanges = false);
                },
                icon: const Icon(Icons.save),
                label: const Text('Sauvegarder'),
              )
            : null,
      ),
    );
  }

  /// Barre d’informations (mots, caractères, etc.)
  Widget _buildInfoBar() {
    final text = _textController.text;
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
          const Spacer(),
          _buildInfoItem('Taille', '${_fontSize.toInt()}pt'),
          const VerticalDivider(),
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
}
