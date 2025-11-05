//lib/shared/mixins/theme_mixin.dart
import 'package:flutter/material.dart';

mixin ThemeMixin {
  ColorScheme colorScheme(BuildContext context) {
    return Theme.of(context).colorScheme;
  }

  TextTheme textTheme(BuildContext context) {
    return Theme.of(context).textTheme;
  }

  bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
}