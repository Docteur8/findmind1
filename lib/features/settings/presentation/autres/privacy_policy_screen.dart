// lib/features/settings/presentation/screens/privacy_policy_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 📄 Écran de la politique de confidentialité de FileMind
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Politique de Confidentialité'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Partager',
            onPressed: () => _sharePolicy(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête
          _buildHeader(context),
          
          const SizedBox(height: 24),
          
          // Date de mise à jour
          _buildUpdateDate(context),
          
          const SizedBox(height: 32),
          
          // 1. Introduction
          _buildSection(
            context,
            icon: Icons.info_outline,
            title: '1. Introduction',
            content: '''
Bienvenue dans FileMind. Nous nous engageons à protéger votre vie privée et vos données personnelles. Cette politique de confidentialité explique comment nous collectons, utilisons, stockons et protégeons vos informations lorsque vous utilisez notre application.

FileMind est conçu avec la confidentialité comme priorité. Toutes vos données restent sur votre appareil et ne sont jamais transmises à nos serveurs.''',
          ),
          
          // 2. Données collectées
          _buildSection(
            context,
            icon: Icons.storage,
            title: '2. Données Collectées',
            content: '''
FileMind collecte et stocke uniquement les données suivantes localement sur votre appareil :

• Fichiers importés : Les fichiers que vous choisissez d'importer dans l'application
• Historique des conversations : Vos interactions avec l'assistant IA
• Préférences utilisateur : Vos paramètres d'application (thème, langue, etc.)
• Clé API : Votre clé API pour les services IA (stockée de manière sécurisée)

IMPORTANT : Aucune de ces données n'est transmise à FileMind ou à des tiers, sauf les requêtes IA envoyées directement à votre fournisseur IA choisi.''',
          ),
          
          // 3. Utilisation des données
          _buildSection(
            context,
            icon: Icons.settings_suggest,
            title: '3. Utilisation des Données',
            content: '''
Vos données sont utilisées exclusivement pour :

• Fournir les fonctionnalités de l'application
• Améliorer votre expérience utilisateur
• Sauvegarder vos préférences et votre historique
• Traiter vos fichiers avec les services IA que vous avez configurés

FileMind n'utilise jamais vos données à des fins publicitaires ou commerciales.''',
          ),
          
          // 4. Services tiers (IA)
          _buildSection(
            context,
            icon: Icons.cloud_outlined,
            title: '4. Services d\'Intelligence Artificielle',
            content: '''
FileMind se connecte aux services IA tiers suivants (selon votre choix) :

• OpenAI (ChatGPT)
• Mistral AI
• Anthropic (Claude)
• DeepSeek

Lorsque vous utilisez les fonctionnalités IA, le contenu de vos fichiers est envoyé à ces services pour traitement. Chaque fournisseur a sa propre politique de confidentialité :

• OpenAI : https://openai.com/privacy
• Mistral AI : https://mistral.ai/terms
• Anthropic : https://www.anthropic.com/privacy
• DeepSeek : https://www.deepseek.com/privacy

Vous gardez le contrôle total : vous pouvez choisir votre fournisseur ou désactiver les fonctionnalités IA.''',
          ),
          
          // 5. Stockage et sécurité
          _buildSection(
            context,
            icon: Icons.security,
            title: '5. Stockage et Sécurité',
            content: '''
Sécurité de vos données :

• Stockage local : Toutes vos données sont stockées exclusivement sur votre appareil
• Chiffrement : Votre clé API est chiffrée avant stockage
• Pas de serveur : FileMind ne possède aucun serveur collectant vos données
• Contrôle total : Vous pouvez supprimer toutes vos données à tout moment depuis les paramètres

Protection de votre clé API :
Votre clé API est stockée de manière sécurisée en utilisant les meilleures pratiques de chiffrement. Elle n'est jamais partagée avec FileMind ou des tiers.''',
          ),
          
          // 6. Analytique
          _buildSection(
            context,
            icon: Icons.analytics,
            title: '6. Analytique et Statistiques',
            content: '''
FileMind inclut une option d'analytique d'usage (désactivée par défaut) :

• Données anonymes uniquement : Aucune donnée personnelle ou contenu de fichier
• Objectif : Améliorer l'application et corriger les bugs
• Contrôle utilisateur : Vous pouvez activer/désactiver cette option à tout moment
• Transparence : Nous collectons uniquement des statistiques d'utilisation générales (ex: fonctionnalité utilisée, crashes)

Ces données sont totalement anonymes et ne peuvent pas être reliées à vous.''',
          ),
          
          // 7. Vos droits
          _buildSection(
            context,
            icon: Icons.verified_user,
            title: '7. Vos Droits',
            content: '''
Vous disposez des droits suivants :

• Accès : Toutes vos données sont accessibles dans l'application
• Modification : Vous pouvez modifier vos préférences à tout moment
• Suppression : Vous pouvez supprimer vos données via "Réinitialiser les paramètres"
• Export : Vous pouvez exporter vos fichiers dans différents formats
• Portabilité : Vos données restent sur votre appareil, vous pouvez les transférer

Pour exercer ces droits, rendez-vous dans Paramètres > Gestion du stockage.''',
          ),
          
          // 8. Données des mineurs
          _buildSection(
            context,
            icon: Icons.child_care,
            title: '8. Protection des Mineurs',
            content: '''
FileMind ne collecte pas sciemment de données personnelles de mineurs de moins de 13 ans. 

Si vous êtes parent et découvrez que votre enfant nous a fourni des informations personnelles, contactez-nous pour que nous puissions supprimer ces informations.''',
          ),
          
          // 9. Modifications
          _buildSection(
            context,
            icon: Icons.update,
            title: '9. Modifications de la Politique',
            content: '''
Nous pouvons mettre à jour cette politique de confidentialité occasionnellement. Les modifications importantes seront communiquées via :

• Notification dans l'application
• Message au lancement après mise à jour
• Date de "Dernière mise à jour" modifiée

Nous vous encourageons à consulter régulièrement cette politique pour rester informé.''',
          ),
          
          // 10. Contact
          _buildSection(
            context,
            icon: Icons.contact_mail,
            title: '10. Nous Contacter',
            content: '''
Pour toute question concernant cette politique de confidentialité ou vos données personnelles, contactez-nous :

• Email : privacy@filemind.app
• Site web : https://filemind.app/privacy
• Support : https://support.filemind.app

Nous nous engageons à répondre dans les 48 heures.''',
          ),
          
          const SizedBox(height: 32),
          
          // Résumé visuel
          _buildSummaryCard(context),
          
          const SizedBox(height: 32),
          
          // Actions
          _buildActions(context),
          
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  /// En-tête avec logo
  Widget _buildHeader(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.privacy_tip,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Politique de Confidentialité',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'FileMind - Assistant Intelligent',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Date de mise à jour
  Widget _buildUpdateDate(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Text(
            'Dernière mise à jour : 31 Octobre 2025',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Section de contenu
  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        initiallyExpanded: false,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Résumé visuel des points clés
  Widget _buildSummaryCard(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green.shade700),
                const SizedBox(width: 8),
                Text(
                  'En Résumé',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryPoint(
              context,
              '✓ Vos données restent sur votre appareil',
            ),
            _buildSummaryPoint(
              context,
              '✓ Aucun serveur FileMind ne collecte vos informations',
            ),
            _buildSummaryPoint(
              context,
              '✓ Vous contrôlez vos données à 100%',
            ),
            _buildSummaryPoint(
              context,
              '✓ Clé API chiffrée et sécurisée',
            ),
            _buildSummaryPoint(
              context,
              '✓ Pas de publicité ni de tracking',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.green.shade900,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }

  /// Actions en bas de page
  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.settings),
            label: const Text('Gérer mes données'),
            onPressed: () {
              Navigator.pop(context);
              // Navigation vers les paramètres
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.contact_support),
            label: const Text('Nous contacter'),
            onPressed: () => _showContactDialog(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  /// Partager la politique
  void _sharePolicy(BuildContext context) {
    Clipboard.setData(
      const ClipboardData(
        text: 'Politique de Confidentialité FileMind\n\n'
            'Consultez notre politique complète dans l\'application FileMind.',
      ),
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lien copié dans le presse-papiers'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Dialogue de contact
  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nous Contacter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContactItem(Icons.email, 'privacy@filemind.app'),
            _buildContactItem(Icons.web, 'https://filemind.app'),
            _buildContactItem(Icons.support, 'support.filemind.app'),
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

  Widget _buildContactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}