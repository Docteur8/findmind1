//lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

/// Utilitaires pour la gestion des dates
class AppDateUtils {
  /// Formate une date et heure complète
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  /// Formate une date relative ("il y a X temps")
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'À l\'instant'; // ✅ Corrigé
    }
    if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    }
    if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    }
    if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} j';
    }
    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
    }
    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'Il y a $months mois';
    }

    final years = (difference.inDays / 365).floor();
    return 'Il y a $years an${years > 1 ? 's' : ''}';
  }

  /// Formate une date pour l'affichage de fichier
  static String formatFileDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui à ${DateFormat('HH:mm').format(dateTime)}'; // ✅ Corrigé
    }

    if (difference.inDays == 1) {
      return 'Hier à ${DateFormat('HH:mm').format(dateTime)}'; // ✅ Corrigé
    }

    if (difference.inDays < 7) {
      return DateFormat('EEEE à HH:mm', 'fr_FR').format(dateTime); // ✅ Corrigé
    }

    return DateFormat('dd MMM yyyy', 'fr_FR').format(dateTime);
  }

  /// Formate une date courte
  static String formatShortDate(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy').format(dateTime);
  }

  /// Formate une heure
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  /// Formate une date longue
  static String formatLongDate(DateTime dateTime) {
    return DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(dateTime);
  }

  /// Vérifie si deux dates sont le même jour
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Vérifie si une date est aujourd'hui
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Vérifie si une date est hier
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }
}
