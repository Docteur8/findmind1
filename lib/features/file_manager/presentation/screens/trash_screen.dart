//lib/features/file_manager/presentation/screens/trash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/text_utils.dart';
import '../../providers/file_provider.dart';
import '../../providers/trash_provider.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';

/// Écran de la corbeille avec restauration et suppression définitive
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Corbeille'),
        actions: [
          Consumer<TrashProvider>(
            builder: (context, provider, child) {
              if (provider.trashItems.isEmpty) return const SizedBox.shrink();

              return IconButton(
                icon: const Icon(Icons.delete_forever),
                tooltip: 'Vider la corbeille',
                onPressed: () => _confirmEmptyTrash(context, provider),
              );
            },
          ),
        ],
      ),
      body: Consumer<TrashProvider>(
        builder: (context, trashProvider, child) {
          if (trashProvider.isLoading) {
            return const LoadingIndicator();
          }

          if (trashProvider.trashItems.isEmpty) {
            return const EmptyState(
              icon: Icons.delete_outline,
              message: 'Corbeille vide',
              subtitle: 'Les fichiers supprimés apparaîtront ici',
            );
          }

          return Column(
            children: [
              _buildInfoBanner(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: trashProvider.trashItems.length,
                  itemBuilder: (context, index) {
                    final item = trashProvider.trashItems[index];

                    return Dismissible(
                      key: Key(item.id),
                      background: _buildDismissBackground(
                        color: Colors.green,
                        icon: Icons.restore,
                        alignment: Alignment.centerLeft,
                        label: 'Restaurer',
                      ),
                      secondaryBackground: _buildDismissBackground(
                        color: Colors.red,
                        icon: Icons.delete_forever,
                        alignment: Alignment.centerRight,
                        label: 'Supprimer',
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          // RESTAURER - Récupérer le FileProvider
                          final fileProvider = Provider.of<FileProvider>(
                            context,
                            listen: false,
                          );
                          final restoredFile = trashProvider.restoreFromTrash(
                            item.id,
                          );

                          if (restoredFile != null) {
                            fileProvider.addFile(restoredFile);
                            _showSnackBar(
                              context,
                              'Fichier restauré',
                              isSuccess: true,
                            );
                          }
                          return false;
                        } else {
                          // Supprimer définitivement
                          final confirmed = await _confirmPermanentDelete(
                            context,
                            item.file.name,
                          );
                          if (confirmed) {
                            trashProvider.permanentlyDelete(item.id);
                            _showSnackBar(
                              context,
                              'Fichier supprimé définitivement',
                            );
                          }
                          return confirmed;
                        }
                      },
                      child: _buildTrashItem(context, item, trashProvider),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Construit la bannière d'information
  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Les fichiers sont conservés 30 jours avant suppression définitive',
              style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit un élément de la corbeille
  Widget _buildTrashItem(BuildContext context, item, TrashProvider provider) {
    final daysLeft = item.daysUntilPermanentDeletion;
    final isExpiringSoon = daysLeft <= 7;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isExpiringSoon
              ? Colors.red.shade100
              : Colors.grey.shade200,
          child: Icon(
            _getFileIcon(item.file.type),
            color: isExpiringSoon ? Colors.red : Colors.grey.shade700,
          ),
        ),
        title: Text(
          item.file.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Supprimé ${AppDateUtils.formatTimeAgo(item.deletedAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            Text(
              '${TextUtils.formatFileSize(item.file.size)} • ${TextUtils.countWords(item.file.content)} mots',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isExpiringSoon
                    ? Colors.red.shade100
                    : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Expire dans $daysLeft jour${daysLeft > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 11,
                  color: isExpiringSoon
                      ? Colors.red.shade900
                      : Colors.orange.shade900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<TrashAction>(
          icon: const Icon(Icons.more_vert),
          onSelected: (action) =>
              _handleTrashAction(context, action, item, provider),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: TrashAction.restore,
              child: Row(
                children: [
                  Icon(Icons.restore, color: Colors.green),
                  SizedBox(width: 8),
                  Text('Restaurer'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: TrashAction.preview,
              child: Row(
                children: [
                  Icon(Icons.visibility),
                  SizedBox(width: 8),
                  Text('Aperçu'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: TrashAction.delete,
              child: Row(
                children: [
                  Icon(Icons.delete_forever, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer définitivement'),
                ],
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  /// Construit l'arrière-plan de dismissible
  Widget _buildDismissBackground({
    required Color color,
    required IconData icon,
    required Alignment alignment,
    required String label,
  }) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Obtient l'icône selon le type de fichier
  IconData _getFileIcon(fileType) {
    final typeStr = fileType.toString();
    if (typeStr.contains('text')) return Icons.description;
    if (typeStr.contains('csv')) return Icons.table_chart;
    if (typeStr.contains('json')) return Icons.code;
    if (typeStr.contains('pdf')) return Icons.picture_as_pdf;
    return Icons.insert_drive_file;
  }

  /// Gère les actions de la corbeille
  void _handleTrashAction(
    BuildContext context,
    TrashAction action,
    item,
    TrashProvider trashProvider,
  ) {
    switch (action) {
      case TrashAction.restore:
        // RESTAURER - Récupérer le FileProvider
        final fileProvider = Provider.of<FileProvider>(context, listen: false);
        final restoredFile = trashProvider.restoreFromTrash(item.id);

        if (restoredFile != null) {
          fileProvider.addFile(restoredFile);
          _showSnackBar(context, 'Fichier restauré', isSuccess: true);
        }
        break;

      case TrashAction.preview:
        _showPreviewDialog(context, item);
        break;

      case TrashAction.delete:
        _confirmAndDelete(context, item, trashProvider);
        break;
    }
  }

  /// Affiche l'aperçu du fichier
  void _showPreviewDialog(BuildContext context, item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.file.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPreviewInfo(
                'Taille',
                TextUtils.formatFileSize(item.file.size),
              ),
              _buildPreviewInfo(
                'Mots',
                TextUtils.countWords(item.file.content).toString(),
              ),
              _buildPreviewInfo(
                'Supprimé',
                AppDateUtils.formatDateTime(item.deletedAt),
              ),
              _buildPreviewInfo(
                'Expire dans',
                '${item.daysUntilPermanentDeletion} jours',
              ),
              const Divider(),
              const Text(
                'Aperçu du contenu:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  TextUtils.truncateWithEllipsis(item.file.content, 200),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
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

  /// Construit une ligne d'information pour l'aperçu
  Widget _buildPreviewInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// Confirme et supprime définitivement
  Future<void> _confirmAndDelete(
    BuildContext context,
    item,
    TrashProvider provider,
  ) async {
    final confirmed = await _confirmPermanentDelete(context, item.file.name);
    if (confirmed) {
      provider.permanentlyDelete(item.id);
      if (context.mounted) {
        _showSnackBar(context, 'Fichier supprimé définitivement');
      }
    }
  }

  /// Confirme la suppression définitive
  Future<bool> _confirmPermanentDelete(
    BuildContext context,
    String fileName,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer définitivement'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer définitivement "$fileName" ?\n\n'
          'Cette action est irréversible.',
        ),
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
    return result ?? false;
  }

  /// Confirme le vidage de la corbeille
  Future<void> _confirmEmptyTrash(
    BuildContext context,
    TrashProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vider la corbeille'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer définitivement tous les fichiers (${provider.trashItems.length}) ?\n\n'
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Vider'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      provider.emptyTrash();
      if (context.mounted) {
        _showSnackBar(context, 'Corbeille vidée');
      }
    }
  }

  /// Affiche un snackbar
  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isSuccess = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Actions disponibles sur un élément de la corbeille
enum TrashAction { restore, preview, delete }
