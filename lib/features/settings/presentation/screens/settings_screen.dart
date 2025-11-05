//lib/features/settings/presentation/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/config/routes.dart';
import '../../../../core/constants/api_constants.dart';
import '../../providers/settings_provider.dart';

/// Écran des paramètres de l'application
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(title: 'Intelligence Artificielle'),
            _AiProviderSection(),
            SizedBox(height: 16),
            _ApiKeySection(),
            SizedBox(height: 16),
            _AiModelSection(),
            SizedBox(height: 16),
            _AiSettingsSection(),

            SizedBox(height: 24),
            _SectionTitle(title: 'Apparence'),
            _ThemeSection(),

            SizedBox(height: 24),
            _SectionTitle(title: 'Fonctionnalités'),
            _FeaturesSection(),

            SizedBox(height: 24),
            _SectionTitle(title: 'Confidentialité'),
            _PrivacySection(),

            SizedBox(height: 24),
            _SectionTitle(title: 'À propos'),
            _AboutSection(),

            SizedBox(height: 32),
            _ResetSection(),
          ],
        ),
      ),
    );
  }
}

/// Titre de section
class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Section du fournisseur IA
class _AiProviderSection extends StatelessWidget {
  const _AiProviderSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.architecture, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Fournisseur IA',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Consumer<SettingsProvider>(
              builder: (context, provider, child) {
                return DropdownButtonFormField<String>(
                  initialValue: provider.preferences.aiProvider,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Sélectionnez un fournisseur',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: ApiConstants.openAI,
                      child: Text('OpenAI (ChatGPT)'),
                    ),
                    DropdownMenuItem(
                      value: ApiConstants.mistralAI,
                      child: Text('Mistral AI'),
                    ),
                    DropdownMenuItem(
                      value: ApiConstants.anthropic,
                      child: Text('Anthropic (Claude)'),
                    ),
                    DropdownMenuItem(
                      value: ApiConstants.deepSeek,
                      child: Text('DeepSeek'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      provider.setAiProvider(value);
                    }
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Section de la clé API
class _ApiKeySection extends StatefulWidget {
  const _ApiKeySection();

  @override
  State<_ApiKeySection> createState() => _ApiKeySectionState();
}

class _ApiKeySectionState extends State<_ApiKeySection> {
  final _apiKeyController = TextEditingController();
  bool _isObscured = true;
  bool _isEditing = false;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadApiKey() async {
    final provider = context.read<SettingsProvider>();
    final prefs = await provider.getPreferences();
    if (mounted) {
      _apiKeyController.text = prefs.apiKey;
    }
  }

  Future<void> _testApiKey() async {
    final provider = context.read<SettingsProvider>();
    setState(() => _isTesting = true);
    
    try {
      final isValid = await provider.testApiKey();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isValid ? 'Clé API valide' : 'Clé API invalide'),
            backgroundColor: isValid ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de test: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isTesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.key, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Clé API ${_getProviderName(provider.preferences.aiProvider)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apiKeyController,
                  enabled: _isEditing,
                  obscureText: _isObscured,
                  decoration: InputDecoration(
                    hintText: _getApiKeyHint(provider.preferences.aiProvider),
                    border: const OutlineInputBorder(),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _isObscured ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isObscured = !_isObscured;
                            });
                          },
                        ),
                        if (!_isEditing) ...[
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              setState(() {
                                _isEditing = true;
                              });
                            },
                          ),
                          if (provider.preferences.isApiKeyValid)
                            IconButton(
                              icon: _isTesting 
                                  ? const CircularProgressIndicator.adaptive(strokeWidth: 2)
                                  : const Icon(Icons.check_circle, color: Colors.green),
                              onPressed: _isTesting ? null : _testApiKey,
                            ),
                        ] else ...[
                          IconButton(
                            icon: const Icon(Icons.check),
                            onPressed: () {
                              _saveApiKey(provider);
                              setState(() {
                                _isEditing = false;
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _loadApiKey();
                              setState(() {
                                _isEditing = false;
                              });
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getApiKeyDescription(provider.preferences.aiProvider),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                if (!provider.preferences.isApiKeyValid && !_isEditing)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Clé API requise pour utiliser les fonctionnalités IA',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getProviderName(String provider) {
    switch (provider) {
      case ApiConstants.openAI:
        return 'OpenAI';
      case ApiConstants.mistralAI:
        return 'Mistral AI';
      case ApiConstants.anthropic:
        return 'Anthropic';
      case ApiConstants.deepSeek:
        return 'DeepSeek';
      default:
        return 'IA';
    }
  }

  String _getApiKeyHint(String provider) {
    switch (provider) {
      case ApiConstants.openAI:
        return 'sk-...';
      case ApiConstants.mistralAI:
        return 'Votre clé Mistral...';
      case ApiConstants.anthropic:
        return 'sk-ant-...';
      case ApiConstants.deepSeek:
        return 'Votre clé DeepSeek...';
      default:
        return 'Entrez votre clé API...';
    }
  }

  String _getApiKeyDescription(String provider) {
    switch (provider) {
      case ApiConstants.openAI:
        return 'Votre clé API OpenAI commence par "sk-"';
      case ApiConstants.mistralAI:
        return 'Votre clé API Mistral AI';
      case ApiConstants.anthropic:
        return 'Votre clé API Anthropic commence par "sk-ant-"';
      case ApiConstants.deepSeek:
        return 'Votre clé API DeepSeek';
      default:
        return 'Votre clé API est stockée en toute sécurité sur votre appareil';
    }
  }

  void _saveApiKey(SettingsProvider provider) {
    provider.saveApiKey(_apiKeyController.text);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Clé API sauvegardée'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

/// Section du modèle IA
class _AiModelSection extends StatelessWidget {
  const _AiModelSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        final models = ApiConstants.getSupportedModels(provider.preferences.aiProvider);
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.smart_toy, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Modèle IA',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: provider.preferences.aiModel,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Sélectionnez un modèle',
                  ),
                  items: models.map((model) {
                    return DropdownMenuItem(
                      value: model,
                      child: Text(_getModelDisplayName(model)),
                    );
                  }).toList(),
                  onChanged: provider.preferences.isApiKeyValid 
                      ? (value) {
                          if (value != null) {
                            provider.setAiModel(value);
                          }
                        }
                      : null,
                ),
                if (!provider.preferences.isApiKeyValid)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Configurez une clé API valide pour sélectionner un modèle',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getModelDisplayName(String model) {
    switch (model) {
      case 'gpt-3.5-turbo':
        return 'GPT-3.5 Turbo (Rapide)';
      case 'gpt-4':
        return 'GPT-4 (Plus puissant)';
      case 'mistral-medium':
        return 'Mistral Medium';
      case 'mistral-large':
        return 'Mistral Large';
      case 'claude-3-sonnet-20240229':
        return 'Claude 3 Sonnet';
      case 'claude-3-opus-20240229':
        return 'Claude 3 Opus';
      case 'deepseek-chat':
        return 'DeepSeek Chat';
      default:
        return model;
    }
  }
}

/// Section des paramètres IA avancés
class _AiSettingsSection extends StatelessWidget {
  const _AiSettingsSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Paramètres avancés',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Temperature
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Température: ${provider.preferences.temperature.toStringAsFixed(1)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Slider(
                            value: provider.preferences.temperature,
                            min: 0.1,
                            max: 1.0,
                            divisions: 9,
                            onChanged: (value) {
                              provider.setTemperature(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Max Tokens
                TextFormField(
                  initialValue: provider.preferences.maxTokens.toString(),
                  decoration: const InputDecoration(
                    labelText: 'Tokens maximum',
                    border: OutlineInputBorder(),
                    suffixText: 'tokens',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final tokens = int.tryParse(value);
                    if (tokens != null && tokens > 0) {
                      provider.setMaxTokens(tokens);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Section du thème
class _ThemeSection extends StatelessWidget {
  const _ThemeSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Consumer<SettingsProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              RadioListTile<ThemeMode>(
                title: const Row(
                  children: [
                    Icon(Icons.brightness_auto, size: 20),
                    SizedBox(width: 12),
                    Text('Automatique'),
                  ],
                ),
                value: ThemeMode.system,
                groupValue: provider.currentThemeMode,
                onChanged: (value) {
                  if (value != null) provider.setThemeMode(value);
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Row(
                  children: [
                    Icon(Icons.light_mode, size: 20),
                    SizedBox(width: 12),
                    Text('Clair'),
                  ],
                ),
                value: ThemeMode.light,
                groupValue: provider.currentThemeMode,
                onChanged: (value) {
                  if (value != null) provider.setThemeMode(value);
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Row(
                  children: [
                    Icon(Icons.dark_mode, size: 20),
                    SizedBox(width: 12),
                    Text('Sombre'),
                  ],
                ),
                value: ThemeMode.dark,
                groupValue: provider.currentThemeMode,
                onChanged: (value) {
                  if (value != null) provider.setThemeMode(value);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section des fonctionnalités
class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Consumer<SettingsProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              SwitchListTile(
                title: const Text('Sauvegarde automatique'),
                subtitle: const Text(
                  'Sauvegarder automatiquement les fichiers importés',
                ),
                secondary: const Icon(Icons.save),
                value: provider.autoSave,
                onChanged: (value) {
                  provider.setAutoSave(value);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Résumé automatique'),
                subtitle: const Text(
                  'Générer automatiquement un résumé pour les nouveaux fichiers',
                ),
                secondary: const Icon(Icons.summarize),
                value: provider.autoSummarize,
                onChanged: (value) {
                  provider.setAutoSummarize(value);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section confidentialité
class _PrivacySection extends StatelessWidget {
  const _PrivacySection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Consumer<SettingsProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              SwitchListTile(
                title: const Text('Analytique d\'usage'),
                subtitle: const Text(
                  'Partager des données d\'usage anonymes pour améliorer l\'application',
                ),
                secondary: const Icon(Icons.analytics),
                value: provider.analyticsEnabled,
                onChanged: (value) {
                  provider.setAnalyticsEnabled(value);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storage),
                title: const Text('Gérer le stockage'),
                subtitle: const Text('Supprimer les fichiers mis en cache'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showStorageManagement(context, provider);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showStorageManagement(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gestion du stockage'),
        content: const Text(
          'Cette action supprimera tous les fichiers temporaires et le cache de l\'application.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              provider.clearCache();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache supprimé')),
              );
            },
            child: const Text('Supprimer le cache'),
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Version'),
            subtitle: const Text('1.0.0'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Politique de confidentialité'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, Routes.privacyPolicy);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('À propos de FileMind'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, Routes.about);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Licences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'FileMind',
                applicationVersion: '1.0.0',
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Section réinitialisation
class _ResetSection extends StatelessWidget {
  const _ResetSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Réinitialisation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Réinitialiser tous les paramètres aux valeurs par défaut.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restore, color: Colors.red),
                label: const Text(
                  'Réinitialiser les paramètres',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () {
                  _confirmReset(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réinitialiser les paramètres'),
        content: const Text(
          'Voulez-vous vraiment réinitialiser tous les paramètres aux valeurs par défaut ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsProvider>().resetToDefaults();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Paramètres réinitialisés')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
  }
}