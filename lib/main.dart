//lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'bootstrap.dart';
import 'core/config/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/providers/settings_provider.dart';

void main() async {
  await bootstrap(() => const FileMindApp());
}

class FileMindApp extends StatelessWidget {
  const FileMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return MaterialApp(
          title: 'FileMind',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsProvider.currentThemeMode,
          initialRoute: Routes.fileHome,
          onGenerateRoute: RouteGenerator.generateRoute,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}