//lib/features/export/presentation/screens/export_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/export_provider.dart';
import '../../../../core/utils/text_utils.dart';

/// Écran d'export amélioré avec formats réels
class EnhancedExportScreen extends StatefulWidget {
  final String content;
  final String? fileName;

  const EnhancedExportScreen({
    super.key,
    required this.content,
    this.fileName,
  });

  @override
  State<EnhancedExportScreen> createState() => _EnhancedExportScreenState();
}

class _EnhancedExportScreenState extends State<EnhancedExportScreen> {
  final _fileNameController = TextEditingController();
  ExportFormat _selectedFormat = ExportFormat.txt;
  bool _isExporting = false;
  String? _exportedPath;

  @override
  void initState() {
    super.initState();
    _fileNameController.text = widget.fileName ?? 'document';
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exporter le fichier'),
        actions: [
          if (_exportedPath != null)
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Partager',
              onPressed: _shareExportedFile,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Aperçu du contenu
            _buildPreviewCard(),
            
            const SizedBox(height: 24),
            
            // Configuration de l'export
            _buildExportConfig(),
            
            const SizedBox(height: 24),
            
            // Sélection du format
            _buildFormatSelection(),
            
            const SizedBox(height: 24),
            
            // Boutons d'action
            _buildActionButtons(),
            
            // Message de succès
            if (_exportedPath != null) _buildSuccessMessage(),
          ],
        ),
      ),
    );
  }

  /// Construit la carte d'aperçu
  Widget _buildPreviewCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.visibility, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Aperçu du contenu',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            
            // Statistiques
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(
                  Icons.text_fields,
                  'Mots',
                  TextUtils.countWords(widget.content).toString(),
                ),
                _buildStat(
                  Icons.format_size,
                  'Caractères',
                  widget.content.length.toString(),
                ),
                _buildStat(
                  Icons.notes,
                  'Lignes',
                  TextUtils.countLines(widget.content).toString(),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Aperçu du texte
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                TextUtils.truncateWithEllipsis(widget.content, 150),
                style: const TextStyle(fontSize: 12),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit une statistique
  Widget _buildStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  /// Construit la configuration d'export
  Widget _buildExportConfig() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configuration',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _fileNameController,
              decoration: InputDecoration(
                labelText: 'Nom du fichier',
                prefixIcon: const Icon(Icons.edit),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit la sélection du format
  Widget _buildFormatSelection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Format d\'export',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExportFormat.values.map((format) {
                return _buildFormatChip(format);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un chip de format
  Widget _buildFormatChip(ExportFormat format) {
    final isSelected = _selectedFormat == format;
    final info = _getFormatInfo(format);
    
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            info['icon'] as IconData,
            size: 18,
            color: isSelected ? Colors.white : info['color'] as Color,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                info['name'] as String,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : null,
                ),
              ),
              Text(
                info['description'] as String,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.white70 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
      selectedColor: info['color'] as Color,
      onSelected: (selected) {
        setState(() {
          _selectedFormat = format;
        });
      },
      padding: const EdgeInsets.all(12),
    );
  }

  /// Obtient les informations d'un format
  Map<String, dynamic> _getFormatInfo(ExportFormat format) {
    switch (format) {
      case ExportFormat.txt:
        return {
          'name': 'TXT',
          'description': 'Texte brut',
          'icon': Icons.description,
          'color': Colors.blue,
        };
      case ExportFormat.pdf:
        return {
          'name': 'PDF',
          'description': 'Document portable',
          'icon': Icons.picture_as_pdf,
          'color': Colors.red,
        };
      case ExportFormat.json:
        return {
          'name': 'JSON',
          'description': 'Données structurées',
          'icon': Icons.code,
          'color': Colors.orange,
        };
      case ExportFormat.markdown:
        return {
          'name': 'Markdown',
          'description': 'Format Markdown',
          'icon': Icons.text_snippet,
          'color': Colors.purple,
        };
      case ExportFormat.html:
        return {
          'name': 'HTML',
          'description': 'Page web',
          'icon': Icons.web,
          'color': Colors.green,
        };
      case ExportFormat.rtf:
        return {
          'name': 'RTF',
          'description': 'Rich Text Format',
          'icon': Icons.article,
          'color': Colors.teal,
        };
    }
  }

  /// Construit les boutons d'action
  Widget _buildActionButtons() {
    return Column(
      children: [
        // Bouton d'export principal
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isExporting ? null : _exportFile,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Icon(Icons.download),
            label: Text(
              _isExporting ? 'Export en cours...' : 'Exporter',
              style: const TextStyle(fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Bouton export tous formats
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _isExporting ? null : _exportAllFormats,
            icon: const Icon(Icons.all_inclusive),
            label: const Text('Exporter tous les formats'),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Construit le message de succès
  Widget _buildSuccessMessage() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export réussi !',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
                Text(
                  'Fichier sauvegardé',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            color: Colors.green.shade700,
            onPressed: _shareExportedFile,
          ),
        ],
      ),
    );
  }

  // ========== ACTIONS ==========

  /// Exporte le fichier
  Future<void> _exportFile() async {
    if (_fileNameController.text.trim().isEmpty) {
      _showSnackBar('Veuillez entrer un nom de fichier', isError: true);
      return;
    }

    setState(() {
      _isExporting = true;
      _exportedPath = null;
    });

    try {
      final provider = context.read<ExportProvider>();
      
      String? path;
      switch (_selectedFormat) {
        case ExportFormat.txt:
          path = await provider.exportAsTxt(
            widget.content,
            _fileNameController.text,
          );
          break;
        case ExportFormat.pdf:
          path = await provider.exportAsPdf(
            widget.content,
            _fileNameController.text,
          );
          break;
        case ExportFormat.json:
          path = await provider.exportAsJson(
            widget.content,
            _fileNameController.text,
          );
          break;
        case ExportFormat.markdown:
          path = await provider.exportAsMarkdown(
            widget.content,
            _fileNameController.text,
          );
          break;
        case ExportFormat.html:
          path = await provider.exportAsHtml(
            widget.content,
            _fileNameController.text,
          );
          break;
        case ExportFormat.rtf:
          path = await provider.exportAsRtf(
            widget.content,
            _fileNameController.text,
          );
          break;
      }

      setState(() {
        _exportedPath = path;
      });

      _showSnackBar('Export réussi !', isSuccess: true);
    } catch (e) {
      _showSnackBar('Erreur: ${e.toString()}', isError: true);
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  /// Exporte dans tous les formats
  Future<void> _exportAllFormats() async {
    if (_fileNameController.text.trim().isEmpty) {
      _showSnackBar('Veuillez entrer un nom de fichier', isError: true);
      return;
    }

    setState(() {
      _isExporting = true;
    });

    try {
      final provider = context.read<ExportProvider>();
      await provider.exportAllFormats(
        widget.content,
        _fileNameController.text,
      );

      _showSnackBar('${ExportFormat.values.length} fichiers exportés !', isSuccess: true);
    } catch (e) {
      _showSnackBar('Erreur: ${e.toString()}', isError: true);
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  /// Partage le fichier exporté
  Future<void> _shareExportedFile() async {
    if (_exportedPath == null) return;

    try {
      final provider = context.read<ExportProvider>();
      await provider.shareFile(_exportedPath!);
    } catch (e) {
      _showSnackBar('Erreur de partage: ${e.toString()}', isError: true);
    }
  }

  /// Affiche un snackbar
  void _showSnackBar(String message, {bool isError = false, bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red
            : isSuccess
                ? Colors.green
                : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Formats d'export disponibles
enum ExportFormat {
  txt,
  pdf,
  json,
  markdown,
  html,
  rtf,
}