//lib/features/file_manager/presentation/screens/file_view_screen.dart
import 'package:findmind/features/file_manager/presentation/screens/file_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/config/routes.dart';
import '../../../../data/models/file_model.dart';
import '../../../chat_ai/providers/chat_provider.dart';
import '../widgets/file_preview_card.dart';
import '../../../../core/utils/text_utils.dart';

/// Écran d'affichage détaillé d'un fichier - AMÉLIORÉ
class FileViewScreen extends StatefulWidget {
  final FileModel file;

  const FileViewScreen({super.key, required this.file});

  @override
  State<FileViewScreen> createState() => _FileViewScreenState();
}

class _FileViewScreenState extends State<FileViewScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showFullContent = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  /// Ouvre l'écran d'édition pour le fichier sélectionné
void _editFile(FileModel file) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => FileEditorScreen(file: file),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.file.name,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          // Bouton d'édition
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Modifier le fichier',
            onPressed: () => _editFile(widget.file),
          ),
          
          // Bouton de chat
          IconButton(
            icon: const Icon(Icons.chat),
            tooltip: 'Discuter avec IA',
            onPressed: () => _openChat(context, widget.file),
          ),
          
          // Menu d'actions
          PopupMenuButton<FileAction>(
            icon: const Icon(Icons.more_vert),
            onSelected: (action) => _handleAction(context, action),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: FileAction.copy,
                child: Row(
                  children: [
                    Icon(Icons.copy),
                    SizedBox(width: 8),
                    Text('Copier le contenu'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: FileAction.export,
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Exporter'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: FileAction.share,
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('Partager'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.visibility), text: 'Aperçu'),
            Tab(icon: Icon(Icons.info_outline), text: 'Détails'),
            Tab(icon: Icon(Icons.auto_awesome), text: 'Actions IA'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Onglet Aperçu
          _buildPreviewTab(),
          
          // Onglet Détails
          _buildDetailsTab(),
          
          // Onglet Actions IA
          _buildAiActionsTab(),
        ],
      ),
    );
  }

  // ========== Onglets ==========

  /// Construit l'onglet d'aperçu
  Widget _buildPreviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carte de prévisualisation
          FilePreviewCard(file: widget.file),
          
          const SizedBox(height: 16),
          
          // Contenu complet
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Contenu complet',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _showFullContent ? Icons.expand_less : Icons.expand_more,
                        ),
                        onPressed: () {
                          setState(() {
                            _showFullContent = !_showFullContent;
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(),
                  
                  // Affichage du contenu
                  Container(
                    constraints: BoxConstraints(
                      maxHeight: _showFullContent ? double.infinity : 300,
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        widget.file.content,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit l'onglet de détails
  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informations générales
          _buildInfoCard(
            title: 'Informations générales',
            icon: Icons.info_outline,
            children: [
              _buildInfoRow('Nom', widget.file.name),
              _buildInfoRow('Type', widget.file.type.toString().split('.').last.toUpperCase()),
              _buildInfoRow('Taille', TextUtils.formatFileSize(widget.file.size)),
              _buildInfoRow('Chemin', widget.file.path.isNotEmpty ? widget.file.path : 'N/A'),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Statistiques du contenu
          _buildInfoCard(
            title: 'Statistiques',
            icon: Icons.analytics_outlined,
            children: [
              _buildInfoRow('Mots', TextUtils.countWords(widget.file.content).toString()),
              _buildInfoRow('Lignes', TextUtils.countLines(widget.file.content).toString()),
              _buildInfoRow('Caractères', widget.file.content.length.toString()),
              _buildInfoRow(
                'Mots moyens/ligne',
                (TextUtils.countWords(widget.file.content) / 
                 TextUtils.countLines(widget.file.content)).toStringAsFixed(1),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Métadonnées
          _buildInfoCard(
            title: 'Métadonnées',
            icon: Icons.calendar_today,
            children: [
              _buildInfoRow('ID', widget.file.id),
              _buildInfoRow(
                'Dernière modification',
                _formatDate(widget.file.lastModified),
              ),
              _buildInfoRow(
                'Format détecté',
                _detectContentFormat(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Construit l'onglet des actions IA
  Widget _buildAiActionsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Actions de traitement
          _buildActionSection(
            title: 'Traitement du contenu',
            icon: Icons.auto_fix_high,
            actions: [
              _buildActionButton(
                label: 'Résumer le fichier',
                subtitle: 'Générer un résumé concis',
                icon: Icons.summarize,
                color: Colors.blue,
                onTap: () => _summarizeFile(context),
              ),
              _buildActionButton(
                label: 'Réorganiser',
                subtitle: 'Restructurer le contenu',
                icon: Icons.auto_awesome_mosaic,
                color: Colors.green,
                onTap: () => _organizeFile(context),
              ),
              _buildActionButton(
                label: 'Extraire infos clés',
                subtitle: 'Identifier les points importants',
                icon: Icons.key,
                color: Colors.orange,
                onTap: () => _extractKeyInfo(context),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Actions d'analyse
          _buildActionSection(
            title: 'Analyse',
            icon: Icons.analytics,
            actions: [
              _buildActionButton(
                label: 'Analyser le sentiment',
                subtitle: 'Détecter le ton et les émotions',
                icon: Icons.psychology,
                color: Colors.purple,
                onTap: () => _analyzeSentiment(context),
              ),
              _buildActionButton(
                label: 'Générer des questions',
                subtitle: 'Créer des questions de compréhension',
                icon: Icons.question_answer,
                color: Colors.teal,
                onTap: () => _generateQuestions(context),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Actions de transformation
          _buildActionSection(
            title: 'Transformation',
            icon: Icons.transform,
            actions: [
              _buildActionButton(
                label: 'Traduire',
                subtitle: 'Traduire dans une autre langue',
                icon: Icons.translate,
                color: Colors.indigo,
                onTap: () => _translateContent(context),
              ),
              _buildActionButton(
                label: 'Améliorer',
                subtitle: 'Réécrire avec un meilleur style',
                icon: Icons.edit,
                color: Colors.pink,
                onTap: () => _improveContent(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ========== Widgets helpers ==========

  /// Construit une carte d'information
  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  /// Construit une ligne d'information
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  /// Construit une section d'action
  Widget _buildActionSection({
    required String title,
    required IconData icon,
    required List<Widget> actions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...actions,
      ],
    );
  }

  /// Construit un bouton d'action
  Widget _buildActionButton({
    required String label,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // ========== Actions ==========

  /// Gère les actions du menu
  void _handleAction(BuildContext context, FileAction action) {
    switch (action) {
      case FileAction.copy:
        _copyContent();
        break;
      case FileAction.export:
        _exportFile(context, widget.file);
        break;
      case FileAction.share:
        _shareContent();
        break;
    }
  }

  /// Copie le contenu dans le presse-papiers
  void _copyContent() {
    Clipboard.setData(ClipboardData(text: widget.file.content));
    _showSnackBar('Contenu copié dans le presse-papiers');
  }

  /// Exporte le fichier
  void _exportFile(BuildContext context, FileModel file) {
    Navigator.pushNamed(context, Routes.export, arguments: file.content);
  }

  /// Partage le contenu
  void _shareContent() {
    // TODO: Implémenter le partage natif
    _showSnackBar('Fonctionnalité de partage à venir');
  }

  /// Ouvre le chat avec l'IA
  void _openChat(BuildContext context, FileModel file) {
    Navigator.pushNamed(context, Routes.chat, arguments: file);
  }

  // ========== Actions IA ==========

  /// Résume le fichier
  void _summarizeFile(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.summarizeFile();
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  /// Réorganise le fichier
  void _organizeFile(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.organizeContent();
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  /// Extrait les informations clés
  void _extractKeyInfo(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.sendMessage('Extrais les informations clés de ce fichier');
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  /// Analyse le sentiment
  void _analyzeSentiment(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.sendMessage('Analyse le sentiment et le ton de ce fichier');
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  /// Génère des questions
  void _generateQuestions(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.sendMessage('Génère 5 questions de compréhension basées sur ce contenu');
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  /// Traduit le contenu
  void _translateContent(BuildContext context) {
    // Dialogue de sélection de langue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Traduire en'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('Anglais', 'english'),
            _buildLanguageOption('Espagnol', 'espagnol'),
            _buildLanguageOption('Allemand', 'allemand'),
            _buildLanguageOption('Italien', 'italien'),
          ],
        ),
      ),
    );
  }

  /// Option de langue pour la traduction
  Widget _buildLanguageOption(String label, String language) {
    return ListTile(
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        final chatProvider = context.read<ChatProvider>();
        chatProvider.setCurrentFile(widget.file);
        chatProvider.sendMessage('Traduis ce contenu en $language');
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      },
    );
  }

  /// Améliore le contenu
  void _improveContent(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setCurrentFile(widget.file);
    chatProvider.sendMessage('Améliore le style et la clarté de ce contenu');
    Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
  }

  // ========== Utilitaires ==========

  /// Formate une date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute}';
  }

  /// Détecte le format du contenu
  String _detectContentFormat() {
    if (TextUtils.isJson(widget.file.content)) {
      return 'JSON';
    } else if (TextUtils.isCsv(widget.file.content)) {
      return 'CSV';
    } else {
      return 'Texte';
    }
  }

  /// Affiche un snackbar
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Actions disponibles sur un fichier
enum FileAction { copy, export, share }