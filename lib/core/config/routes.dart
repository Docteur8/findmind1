// lib/core/config/routes.dart - MISE À JOUR
import 'package:flutter/material.dart';
import '../../features/file_manager/presentation/screens/file_creator_screen.dart';
import '../../features/file_manager/presentation/screens/file_home_screen.dart';
import '../../features/file_manager/presentation/screens/file_view_screen.dart';
import '../../features/file_manager/presentation/screens/file_editor_screen.dart';
import '../../features/chat_ai/presentation/screens/chat_screen.dart';
import '../../features/file_manager/presentation/screens/trash_screen.dart';
import '../../features/settings/presentation/autres/about_screen.dart';
import '../../features/settings/presentation/autres/privacy_policy_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/export/presentation/screens/export_screen.dart';
import '../../data/models/file_model.dart';

/// Classe contenant toutes les routes de l'application
class Routes {
  static const String fileHome = '/';
  static const String fileView = '/file-view';
  static const String fileEditor = '/file-editor';
  static const String chat = '/chat';
  static const String aiActions = '/ai-actions';
  static const String settings = '/settings';
  static const String export = '/export';
  static const String trash = '/trash';
  static const String enhancedExport = '/enhanced-export';
  static const String fileCreator = '/file-creator';
  static const String privacyPolicy = '/privacy-policy';
  static const String about = '/about';
}

/// Générateur de routes pour l'application
class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.fileHome:
        return MaterialPageRoute(builder: (_) => const FileHomeScreen());

      case Routes.fileView:
        if (settings.arguments is FileModel) {
          final file = settings.arguments as FileModel;
          return MaterialPageRoute(builder: (_) => FileViewScreen(file: file));
        }
        return _errorRoute('Argument invalide pour FileView');
        
      case Routes.fileCreator:
        return MaterialPageRoute(builder: (_) => const FileCreatorScreen());

      case Routes.fileEditor:
        if (settings.arguments is FileModel) {
          final file = settings.arguments as FileModel;
          return MaterialPageRoute(
            builder: (_) => FileEditorScreen(file: file),
          );
        }
        return _errorRoute('Argument invalide pour FileEditor');

      case Routes.chat:
        final file = settings.arguments as FileModel?;
        return MaterialPageRoute(builder: (_) => ChatScreen(file: file));

      case Routes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case Routes.export:
        if (settings.arguments is String) {
          final content = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => EnhancedExportScreen(content: content),
          );
        }
        return _errorRoute('Argument invalide pour Export');

      case Routes.trash:
        return MaterialPageRoute(builder: (_) => const TrashScreen());

      case Routes.privacyPolicy:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());

      case Routes.about:
        return MaterialPageRoute(builder: (_) => const AboutScreen());

      default:
        return _errorRoute('Route non trouvée: ${settings.name}');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

