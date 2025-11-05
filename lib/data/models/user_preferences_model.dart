//lib/data/models/user_preferences_model.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/api_constants.dart';

class UserPreferencesModel {
  final String apiKey;
  final ThemeMode themeMode;
  final String aiModel;
  final bool autoSave;
  final List<String> recentFiles;
  final String aiProvider;
  final bool analyticsEnabled;
  final bool autoSummarize;
  final int maxTokens;
  final double temperature;

  const UserPreferencesModel({
    required this.apiKey,
    required this.themeMode,
    required this.aiModel,
    required this.autoSave,
    required this.recentFiles,
    required this.aiProvider,
    this.analyticsEnabled = false,
    this.autoSummarize = false,
    this.maxTokens = 2000,
    this.temperature = 0.7,
  });

  factory UserPreferencesModel.defaults() {
    return UserPreferencesModel(
      apiKey: '',
      themeMode: ThemeMode.system,
      aiModel: AppConstants.defaultAiModel,
      autoSave: true,
      recentFiles: [],
      aiProvider: ApiConstants.openAI,
      analyticsEnabled: false,
      autoSummarize: false,
      maxTokens: 2000,
      temperature: 0.7,
    );
  }

  UserPreferencesModel copyWith({
    String? apiKey,
    ThemeMode? themeMode,
    String? aiModel,
    bool? autoSave,
    List<String>? recentFiles,
    String? aiProvider,
    bool? analyticsEnabled,
    bool? autoSummarize,
    int? maxTokens,
    double? temperature,
  }) {
    return UserPreferencesModel(
      apiKey: apiKey ?? this.apiKey,
      themeMode: themeMode ?? this.themeMode,
      aiModel: aiModel ?? this.aiModel,
      autoSave: autoSave ?? this.autoSave,
      recentFiles: recentFiles ?? this.recentFiles,
      aiProvider: aiProvider ?? this.aiProvider,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      autoSummarize: autoSummarize ?? this.autoSummarize,
      maxTokens: maxTokens ?? this.maxTokens,
      temperature: temperature ?? this.temperature,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apiKey': apiKey,
      'themeMode': themeMode.toString(),
      'aiModel': aiModel,
      'autoSave': autoSave,
      'recentFiles': recentFiles,
      'aiProvider': aiProvider,
      'analyticsEnabled': analyticsEnabled,
      'autoSummarize': autoSummarize,
      'maxTokens': maxTokens,
      'temperature': temperature,
    };
  }

  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) {
    return UserPreferencesModel(
      apiKey: json['apiKey'] ?? '',
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.toString() == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      aiModel: json['aiModel'] ?? AppConstants.defaultAiModel,
      autoSave: json['autoSave'] ?? true,
      recentFiles: List<String>.from(json['recentFiles'] ?? []),
      aiProvider: json['aiProvider'] ?? ApiConstants.openAI,
      analyticsEnabled: json['analyticsEnabled'] ?? false,
      autoSummarize: json['autoSummarize'] ?? false,
      maxTokens: json['maxTokens'] ?? 2000,
      temperature: (json['temperature'] ?? 0.7).toDouble(),
    );
  }

  bool get isApiKeyValid {
    if (apiKey.isEmpty) return false;
    
    switch (aiProvider) {
      case ApiConstants.openAI:
        return apiKey.startsWith('sk-') && apiKey.length > 20;
      case ApiConstants.mistralAI:
        return apiKey.startsWith('') && apiKey.isNotEmpty;
      case ApiConstants.anthropic:
        return apiKey.startsWith('sk-') && apiKey.length > 20;
      case ApiConstants.deepSeek:
        return apiKey.startsWith('') && apiKey.isNotEmpty;
      default:
        return apiKey.isNotEmpty;
    }
  }
}