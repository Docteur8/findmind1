// lib/features/settings/presentation/screens/about_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 📱 Écran "À propos" complet de FileMind
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À propos'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Logo et nom de l'app
          _buildAppHeader(context),
          
          const SizedBox(height: 32),
          
          // Informations de version
          _buildVersionInfo(context),
          
          const SizedBox(height: 24),
          
          // Description
          _buildDescription(context),
          
          const SizedBox(height: 24),
          
          // Fonctionnalités
          _buildFeatures(context),
          
          const SizedBox(height: 24),
          
          // Technologies
          _buildTechnologies(context),
          
          const SizedBox(height: 24),
          
          // Équipe
          _buildTeam(context),
          
          const SizedBox(height: 24),
          
          // Liens utiles
          _buildLinks(context),
          
          const SizedBox(height: 24),
          
          // Crédits et licences
          _buildCredits(context),
          
          const SizedBox(height: 32),
          
          // Copyright
          _buildCopyright(context),
          
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildAppHeader(BuildContext context) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                Icons.lightbulb_outline,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'FileMind',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Assistant Intelligent pour Fichiers',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionInfo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow(
              context,
              icon: Icons.info_outline,
              label: 'Version',
              value: '1.0.0',
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.code,
              label: 'Build',
              value: '2025.10.31',
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.phone_android,
              label: 'Plateforme',
              value: 'Android • iOS • Windows • macOS • Linux',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'FileMind est un assistant intelligent conçu pour vous aider à gérer, analyser et optimiser vos fichiers grâce à l\'intelligence artificielle.\n\n'
              'Que vous ayez besoin de résumer des documents, de réorganiser du contenu, de traduire des textes ou d\'extraire des informations clés, FileMind est là pour vous assister.\n\n'
              'Avec un support multi-formats (TXT, CSV, JSON, PDF, DOCX, Markdown) et l\'intégration des meilleurs modèles IA (OpenAI, Mistral, Anthropic, DeepSeek), FileMind devient votre compagnon indispensable pour la gestion documentaire.',
              style: TextStyle(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatures(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.star,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Fonctionnalités Principales',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildFeatureItem(
              context,
              icon: Icons.summarize,
              title: 'Résumé Intelligent',
              description: 'Génération automatique de résumés concis',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.auto_awesome_mosaic,
              title: 'Réorganisation',
              description: 'Restructuration logique du contenu',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.translate,
              title: 'Traduction Multi-Langues',
              description: 'Support de 10+ langues',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.key,
              title: 'Extraction d\'Info',
              description: 'Identification des points clés',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.psychology,
              title: 'Analyse de Sentiment',
              description: 'Détection du ton et des émotions',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.question_answer,
              title: 'Chat Intelligent',
              description: 'Conversation contextuelle sur vos fichiers',
            ),
            _buildFeatureItem(
              context,
              icon: Icons.download,
              title: 'Export Multi-Format',
              description: 'TXT, PDF, JSON, HTML, RTF, Markdown',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnologies(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.build,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Technologies Utilisées',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTechChip(context, 'Flutter', Colors.blue),
                _buildTechChip(context, 'Dart', Colors.cyan),
                _buildTechChip(context, 'OpenAI API', Colors.green),
                _buildTechChip(context, 'Mistral AI', Colors.orange),
                _buildTechChip(context, 'Anthropic', Colors.purple),
                _buildTechChip(context, 'DeepSeek', Colors.indigo),
                _buildTechChip(context, 'Provider', Colors.teal),
                _buildTechChip(context, 'Clean Architecture', Colors.pink),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeam(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.people,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Équipe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'FileMind est développé avec passion par une équipe dédiée à créer les meilleurs outils de productivité assistés par IA.\n\n'
              'Nous croyons en la puissance de l\'intelligence artificielle pour simplifier et améliorer notre travail quotidien.',
              style: TextStyle(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinks(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.web),
            title: const Text('Site Web'),
            subtitle: const Text('https://filemind.app'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _launchURL('https://filemind.app'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.support),
            title: const Text('Support'),
            subtitle: const Text('support@filemind.app'),
            trailing: const Icon(Icons.email),
            onTap: () => _launchURL('mailto:support@filemind.app'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('GitHub'),
            subtitle: const Text('Contribuer au projet'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _launchURL('https://github.com/filemind'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report),
            title: const Text('Signaler un Bug'),
            subtitle: const Text('Aidez-nous à améliorer'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _launchURL('https://github.com/filemind/issues'),
          ),
        ],
      ),
    );
  }

  Widget _buildCredits(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Crédits & Licences',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'FileMind utilise des bibliothèques open-source exceptionnelles.\n\n'
              'Un grand merci à toutes les personnes qui contribuent à ces projets.',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              icon: const Icon(Icons.list_alt),
              label: const Text('Voir toutes les licences'),
              onPressed: () {
                showLicensePage(
                  context: context,
                  applicationName: 'FileMind',
                  applicationVersion: '1.0.0',
                  applicationIcon: Icon(
                    Icons.lightbulb_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyright(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 16),
        Text(
          '© 2025 FileMind. Tous droits réservés.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Fait avec ❤️ pour simplifier votre vie',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Helper widgets

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechChip(BuildContext context, String label, Color color) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}