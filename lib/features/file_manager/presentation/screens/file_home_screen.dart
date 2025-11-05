//lib/features/file_manager/presentation/screens/file_home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/config/routes.dart';
import '../../../../data/models/file_model.dart';
import '../../providers/file_provider.dart';
import '../widgets/file_list_tile.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';

/// Écran d'accueil pour la gestion des fichiers - CORRIGÉ
class FileHomeScreen extends StatefulWidget {
  const FileHomeScreen({super.key});

  @override
  State<FileHomeScreen> createState() => _FileHomeScreenState();
}

class _FileHomeScreenState extends State<FileHomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  SortType _sortType = SortType.date;
  bool _sortAscending = false;

  void _createFile(BuildContext context) {
    Navigator.pushNamed(context, Routes.fileCreator);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ajout du Drawer pour navigation facile
      drawer: _buildNavigationDrawer(),

      appBar: AppBar(
        title: const Text('Mes Fichiers'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: _toggleSearch),
          PopupMenuButton<SortType>(
            icon: const Icon(Icons.sort),
            onSelected: _onSortSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortType.name,
                child: Row(
                  children: [
                    Icon(Icons.sort_by_alpha),
                    SizedBox(width: 8),
                    Text('Nom'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: SortType.date,
                child: Row(
                  children: [
                    Icon(Icons.access_time),
                    SizedBox(width: 8),
                    Text('Date'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: SortType.size,
                child: Row(
                  children: [
                    Icon(Icons.data_usage),
                    SizedBox(width: 8),
                    Text('Taille'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche conditionnelle
          if (_searchController.text.isNotEmpty || _isSearching)
            _buildSearchBar(),

          // Carte d'information avec boutons d'action
          _buildQuickActionsCard(),

          // Liste des fichiers
          Expanded(
            child: Consumer<FileProvider>(
              builder: (context, provider, child) {
                // Gestion de l'erreur
                if (provider.errorMessage != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _showError(provider.errorMessage!);
                    provider.clearError();
                  });
                }

                // Affichage du chargement
                if (provider.isLoading && !provider.hasFiles) {
                  return const LoadingIndicator();
                }

                // Filtrage et tri des fichiers
                List<FileModel> files = provider.files;

                if (_searchQuery.isNotEmpty) {
                  files = provider.searchFiles(_searchQuery);
                }

                // État vide
                if (files.isEmpty) {
                  return EmptyState(
                    icon: _searchQuery.isNotEmpty
                        ? Icons.search_off
                        : Icons.folder_open,
                    message: _searchQuery.isNotEmpty
                        ? 'Aucun fichier trouvé'
                        : 'Aucun fichier importé',
                    subtitle: _searchQuery.isNotEmpty
                        ? 'Essayez une autre recherche'
                        : 'Importez ou créez un fichier pour commencer', // ← Message mis à jour
                  );
                }

                // Liste des fichiers avec RefreshIndicator
                return RefreshIndicator(
                  onRefresh: () => provider.refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: files.length,
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return Dismissible(
                        key: Key(file.id),
                        background: _buildDismissBackground(
                          Colors.red,
                          Icons.delete,
                          Alignment.centerRight,
                        ),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) => _confirmDelete(file),
                        onDismissed: (direction) =>
                            provider.deleteFile(file.id),
                        child: FileListTile(
                          file: file,
                          onTap: () => _openFile(context, file),
                          onDelete: () => _deleteFile(context, provider, file),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Boutons flottants multiples
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ✅ NOUVEAU: Bouton Créer
          FloatingActionButton(
            heroTag: 'create',
            mini: true,
            backgroundColor: Colors.green,
            onPressed: () => _createFile(context),
            tooltip: 'Créer un fichier',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),

          // Bouton Chat IA (existant)
          FloatingActionButton(
            heroTag: 'chat',
            mini: true,
            backgroundColor: Colors.purple,
            onPressed: () => _openChat(context),
            tooltip: 'Chat avec IA',
            child: const Icon(Icons.chat),
          ),
          const SizedBox(height: 10),

          // Bouton d'importation principal (existant)
          FloatingActionButton(
            heroTag: 'import',
            onPressed: () => _importFile(context),
            tooltip: 'Importer un fichier',
            child: const Icon(Icons.file_upload),
          ),
        ],
      ),
    );
  }

  // ========== Widgets ==========

  /// Construit le drawer de navigation
  Widget _buildNavigationDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Text(
                  'FileMind',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Assistant intelligent',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),

          // Navigation vers Mes Fichiers
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Mes Fichiers'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),

          // Navigation vers Chat IA
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Chat avec IA'),
            onTap: () {
              Navigator.pop(context);
              _openChat(context);
            },
          ),

          const Divider(),

          // Fonctionnalités IA
          ListTile(
            leading: const Icon(Icons.summarize),
            title: const Text('Résumé rapide'),
            subtitle: const Text('Résumer un fichier'),
            onTap: () {
              Navigator.pop(context);
              _showQuickSummaryDialog();
            },
          ),

          ListTile(
            leading: const Icon(Icons.auto_awesome_mosaic),
            title: const Text('Réorganiser'),
            subtitle: const Text('Restructurer du contenu'),
            onTap: () {
              Navigator.pop(context);
              _showQuickOrganizeDialog();
            },
          ),

          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Traduction'),
            subtitle: const Text('Traduire du texte'),
            onTap: () {
              Navigator.pop(context);
              _showTranslationDialog();
            },
          ),

          ListTile(
            leading: const Icon(Icons.psychology),
            title: const Text('Analyse sentiment'),
            subtitle: const Text('Analyser le ton'),
            onTap: () {
              Navigator.pop(context);
              _showSentimentDialog();
            },
          ),

          const Divider(),
          // NOUVEAU : Navigation vers la Corbeille
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Corbeille'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, Routes.trash);
            },
          ),
          // Paramètres
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, Routes.settings);
            },
          ),

          // À propos
          // À propos
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('À propos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, Routes.about);
            },
          ),
        ],
      ),
    );
  }

  /// Carte des actions rapides
  Widget _buildQuickActionsCard() {
    return Card(
      margin: const EdgeInsets.all(16),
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
                ),
                const SizedBox(width: 8),
                Text(
                  'Actions rapides IA',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildActionChip(
                  label: 'Résumer',
                  icon: Icons.summarize,
                  color: Colors.blue,
                  onTap: _showQuickSummaryDialog,
                ),
                _buildActionChip(
                  label: 'Réorganiser',
                  icon: Icons.auto_awesome_mosaic,
                  color: Colors.green,
                  onTap: _showQuickOrganizeDialog,
                ),
                _buildActionChip(
                  label: 'Traduire',
                  icon: Icons.translate,
                  color: Colors.orange,
                  onTap: _showTranslationDialog,
                ),
                _buildActionChip(
                  label: 'Analyser',
                  icon: Icons.psychology,
                  color: Colors.purple,
                  onTap: _showSentimentDialog,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un chip d'action
  Widget _buildActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: color.withOpacity(0.1),
    );
  }

  /// Construit la barre de recherche
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Rechercher un fichier...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearSearch,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  /// Construit l'arrière-plan de suppression
  Widget _buildDismissBackground(
    Color color,
    IconData icon,
    Alignment alignment,
  ) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Icon(icon, color: Colors.white),
    );
  }

  // ========== Actions ==========

  bool _isSearching = false;

  /// Active/désactive la recherche
  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  /// Efface la recherche
  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
    });
  }

  /// Gère le tri
  void _onSortSelected(SortType sortType) {
    setState(() {
      if (_sortType == sortType) {
        _sortAscending = !_sortAscending;
      } else {
        _sortType = sortType;
        _sortAscending = false;
      }
    });

    final provider = context.read<FileProvider>();

    switch (sortType) {
      case SortType.name:
        provider.sortByName(ascending: _sortAscending);
        break;
      case SortType.date:
        provider.sortByDate(ascending: _sortAscending);
        break;
      case SortType.size:
        provider.sortBySize(ascending: _sortAscending);
        break;
    }
  }

  /// Ouvre un fichier
  void _openFile(BuildContext context, FileModel file) {
    Navigator.pushNamed(context, Routes.fileView, arguments: file);
  }

  /// Ouvre le chat IA
  void _openChat(BuildContext context) {
    Navigator.pushNamed(context, Routes.chat);
  }

  /// Importe un fichier
  void _importFile(BuildContext context) {
    final provider = context.read<FileProvider>();
    provider.importFile();
  }

  /// Supprime un fichier avec confirmation
  void _deleteFile(
    BuildContext context,
    FileProvider provider,
    FileModel file,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le fichier'),
        content: Text('Voulez-vous vraiment supprimer "${file.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteFile(file.id);
              Navigator.pop(context);
              _showSuccess('Fichier supprimé');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  /// Confirmation de suppression pour le Dismissible
  Future<bool> _confirmDelete(FileModel file) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le fichier'),
        content: Text('Voulez-vous vraiment supprimer "${file.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (result == true) {
      _showSuccess('Fichier supprimé');
    }

    return result ?? false;
  }

  // ========== Dialogues pour actions rapides ==========

  /// Affiche le dialogue de résumé rapide
  void _showQuickSummaryDialog() {
    final provider = context.read<FileProvider>();

    if (!provider.hasFiles) {
      _showError('Aucun fichier disponible à résumer');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Résumé rapide'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sélectionnez un fichier à résumer :'),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: provider.files.length,
                itemBuilder: (context, index) {
                  final file = provider.files[index];
                  return ListTile(
                    leading: const Icon(Icons.description),
                    title: Text(file.name),
                    onTap: () {
                      Navigator.pop(context);
                      _summarizeFile(file);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  /// Affiche le dialogue de réorganisation
  void _showQuickOrganizeDialog() {
    final provider = context.read<FileProvider>();

    if (!provider.hasFiles) {
      _showError('Aucun fichier disponible à réorganiser');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réorganiser le contenu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sélectionnez un fichier à réorganiser :'),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: provider.files.length,
                itemBuilder: (context, index) {
                  final file = provider.files[index];
                  return ListTile(
                    leading: const Icon(Icons.auto_awesome_mosaic),
                    title: Text(file.name),
                    onTap: () {
                      Navigator.pop(context);
                      _organizeFile(file);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  /// Dialogue de traduction
  void _showTranslationDialog() {
    _showError('Fonctionnalité de traduction à venir');
  }

  /// Dialogue d'analyse de sentiment
  void _showSentimentDialog() {
    _showError('Fonctionnalité d\'analyse à venir');
  }

  /// Affiche le dialogue À propos
  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'FileMind',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.lightbulb_outline, size: 48),
      children: [
        const Text(
          'Assistant intelligent pour l\'analyse et la gestion de fichiers.',
        ),
        const SizedBox(height: 16),
        const Text('Fonctionnalités :'),
        const Text('• Résumé automatique'),
        const Text('• Réorganisation de contenu'),
        const Text('• Chat avec IA'),
        const Text('• Support multi-formats'),
      ],
    );
  }

  /// Résume un fichier
  void _summarizeFile(FileModel file) {
    Navigator.pushNamed(context, Routes.fileView, arguments: file);
  }

  /// Réorganise un fichier
  void _organizeFile(FileModel file) {
    Navigator.pushNamed(context, Routes.fileView, arguments: file);
  }

  /// Affiche une erreur
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  /// Affiche un message de succès
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Types de tri disponibles
enum SortType { name, date, size }
