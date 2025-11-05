import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/config/routes.dart';
import '../../providers/ai_actions_provider.dart';
import '../../../../domain/usecases/organize_content_usecase.dart';
import '../../../../shared/widgets/loading_indicator.dart';

/// Écran centralisé pour toutes les actions IA
class AiActionsScreen extends StatefulWidget {
  final FileModel file;

  const AiActionsScreen({super.key, required this.file});

  @override
  State<AiActionsScreen> createState() => _AiActionsScreenState();
}

class _AiActionsScreenState extends State<AiActionsScreen> {
  String? _selectedAction;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Actions IA'),
            Text(
              widget.file.name,
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: _isProcessing
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête
                  _buildHeader(),
                  
                  const SizedBox(height: 24),
                  
                  // Section Résumé
                  _buildSection(
                    title: 'Résumé',
                    icon: Icons.summarize,
                    color: Colors.blue,
                    actions: [
                      _buildActionCard(
                        title: 'Résumé simple',
                        description: 'Génère un résumé concis du document',
                        icon: Icons.short_text,
                        onTap: () => _executeSummarize(simple: true),
                      ),
                      _buildActionCard(
                        title: 'Résumé structuré',
                        description: 'Résumé avec points clés et statistiques',
                        icon: Icons.list_alt,
                        onTap: () => _executeSummarize(structured: true),
                      ),
                      _buildActionCard(
                        title: 'Résumé court',
                        description: 'Maximum 100 mots',
                        icon: Icons.compress,
                        onTap: () => _executeSummarize(maxLength: 100),
                      ),
                      _buildActionCard(
                        title: 'Résumé détaillé',
                        description: 'Maximum 500 mots',
                        icon: Icons.article,
                        onTap: () => _executeSummarize(maxLength: 500),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Section Organisation
                  _buildSection(
                    title: 'Organisation',
                    icon: Icons.auto_awesome_mosaic,
                    color: Colors.green,
                    actions: [
                      _buildActionCard(
                        title: 'Chronologique',
                        description: 'Organiser par ordre temporel',
                        icon: Icons.access_time,
                        onTap: () => _executeOrganize(OrganizationType.chronological),
                      ),
                      _buildActionCard(
                        title: 'Par thème',
                        description: 'Regrouper par sujets similaires',
                        icon: Icons.category,
                        onTap: () => _executeOrganize(OrganizationType.byTopic),
                      ),
                      _buildActionCard(
                        title: 'Par importance',
                        description: 'Du plus au moins important',
                        icon: Icons.priority_high,
                        onTap: () => _executeOrganize(OrganizationType.byImportance),
                      ),
                      _buildActionCard(
                        title: 'Hiérarchique',
                        description: 'Avec sections et sous-sections',
                        icon: Icons.account_tree,
                        onTap: () => _executeOrganize(OrganizationType.hierarchical),
                      ),
                      _buildActionCard(
                        title: 'Alphabétique',
                        description: 'Ordre A-Z',
                        icon: Icons.sort_by_alpha,
                        onTap: () => _executeOrganize(OrganizationType.alphabetical),
                      ),
                      _buildActionCard(
                        title: 'Logique progressif',
                        description: 'Ordre naturel de compréhension',
                        icon: Icons.linear_scale,
                        onTap: () => _executeOrganize(OrganizationType.logical),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Section Extraction
                  _buildSection(
                    title: 'Extraction',
                    icon: Icons.key,
                    color: Colors.orange,
                    actions: [
                      _buildActionCard(
                        title: 'Informations clés',
                        description: 'Extraire tous les éléments importants',
                        icon: Icons.star,
                        onTap: () => _executeExtract(),
                      ),
                      _buildActionCard(
                        title: 'Dates importantes',
                        description: 'Extraire uniquement les dates',
                        icon: Icons.event,
                        onTap: () => _executeExtract(fields: ['dates']),
                      ),
                      _buildActionCard(
                        title: 'Noms et entités',
                        description: 'Extraire personnes et organisations',
                        icon: Icons.person,
                        onTap: () => _executeExtract(fields: ['noms', 'entités']),
                      ),
                      _buildActionCard(
                        title: 'Chiffres et stats',
                        description: 'Extraire données numériques',
                        icon: Icons.numbers,
                        onTap: () => _executeExtract(fields: ['chiffres', 'statistiques']),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Section Analyse
                  _buildSection(
                    title: 'Analyse',
                    icon: Icons.psychology,
                    color: Colors.purple,
                    actions: [
                      _buildActionCard(
                        title: 'Analyse sentiment',
                        description: 'Détecter le ton et les émotions',
                        icon: Icons.mood,
                        onTap: () => _executeAnalyzeSentiment(),
                      ),
                      _buildActionCard(
                        title: 'Générer questions',
                        description: '5 questions de compréhension',
                        icon: Icons.quiz,
                        onTap: () => _executeGenerateQuestions(5),
                      ),
                      _buildActionCard(
                        title: 'Questions avancées',
                        description: '10 questions variées',
                        icon: Icons.question_answer,
                        onTap: () => _executeGenerateQuestions(10),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Section Traduction
                  _buildSection(
                    title: 'Traduction',
                    icon: Icons.translate,
                    color: Colors.indigo,
                    actions: [
                      _buildActionCard(
                        title: 'Anglais',
                        description: 'Traduire en anglais',
                        icon: Icons.flag,
                        onTap: () => _executeTranslate('english'),
                      ),
                      _buildActionCard(
                        title: 'Espagnol',
                        description: 'Traduire en espagnol',
                        icon: Icons.flag,
                        onTap: () => _executeTranslate('espagnol'),
                      ),
                      _buildActionCard(
                        title: 'Allemand',
                        description: 'Traduire en allemand',
                        icon: Icons.flag,
                        onTap: () => _executeTranslate('allemand'),
                      ),
                      _buildActionCard(
                        title: 'Italien',
                        description: 'Traduire en italien',
                        icon: Icons.flag,
                        onTap: () => _executeTranslate('italien'),
                      ),
                      _buildActionCard(
                        title: 'Chinois',
                        description: 'Traduire en chinois',
                        icon: Icons.flag,
                        onTap: () => _executeTranslate('chinois'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  /// Construit l'en-tête
  Widget _buildHeader() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Actions IA disponibles',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Sélectionnez une action pour traiter votre fichier',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            Row(
              children: [
                _buildInfoChip(Icons.description, widget.file.name),
                const SizedBox(width: 8),
                _buildInfoChip(Icons.text_fields, '${_getWordCount()} mots'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit une section d'actions
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> actions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...actions,
      ],
    );
  }

  /// Construit une carte d'action
  Widget _buildActionCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  /// Construit un chip d'information
  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      labelStyle: const TextStyle(fontSize: 12),
    );
  }

  /// Compte les mots
  int _getWordCount() {
    return widget.file.content.split(RegExp(r'\s+')).length;
  }

  // ========== Exécution des actions ==========

  /// Exécute un résumé
  Future<void> _executeSummarize({
    bool simple = false,
    bool structured = false,
    int? maxLength,
  }) async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      
      if (structured) {
        await provider.summarizeStructured(widget.file);
      } else {
        await provider.summarize(widget.file, maxLength: maxLength);
      }
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors du résumé: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Exécute une réorganisation
  Future<void> _executeOrganize(OrganizationType type) async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      await provider.organize(widget.file, type: type);
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors de la réorganisation: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Exécute une extraction
  Future<void> _executeExtract({List<String>? fields}) async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      await provider.extractKeyInfo(widget.file, fields: fields);
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors de l\'extraction: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Exécute une analyse de sentiment
  Future<void> _executeAnalyzeSentiment() async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      await provider.analyzeSentiment(widget.file);
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors de l\'analyse: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Exécute une génération de questions
  Future<void> _executeGenerateQuestions(int count) async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      await provider.generateQuestions(widget.file, count: count);
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors de la génération: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Exécute une traduction
  Future<void> _executeTranslate(String language) async {
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AiActionsProvider>();
      await provider.translate(widget.file, targetLanguage: language);
      
      if (mounted) {
        Navigator.pushNamed(context, Routes.chat, arguments: widget.file);
      }
    } catch (e) {
      _showError('Erreur lors de la traduction: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Affiche une erreur
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}