import 'package:intl/intl.dart';

/// Utilitaires de formatage de dates
class AppDateUtils {
  AppDateUtils._();

  static final _fmt       = DateFormat('dd MMM yyyy', 'fr_FR');
  static final _fmtShort  = DateFormat('dd/MM', 'fr_FR');
  static final _fmtFull   = DateFormat('dd MMM yyyy à HH:mm', 'fr_FR');

  static String format(DateTime? date) {
    if (date == null) return '—';
    return _fmt.format(date);
  }

  static String formatShort(DateTime? date) {
    if (date == null) return '—';
    return _fmtShort.format(date);
  }

  static String formatFull(DateTime? date) {
    if (date == null) return '—';
    return _fmtFull.format(date);
  }

  static String timeAgo(DateTime? date) {
    if (date == null) return '—';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1)  return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1)    return 'Hier';
    if (diff.inDays < 7)     return 'Il y a ${diff.inDays} jours';
    return _fmt.format(date);
  }

  static int joursRestants(DateTime? dateRetour) {
    if (dateRetour == null) return 0;
    return dateRetour.difference(DateTime.now()).inDays.clamp(0, 999);
  }

  static bool isEnRetard(DateTime? dateRetour) {
    if (dateRetour == null) return false;
    return DateTime.now().isAfter(dateRetour);
  }

  static int joursRetard(DateTime? dateRetour) {
    if (dateRetour == null) return 0;
    if (!isEnRetard(dateRetour)) return 0;
    return DateTime.now().difference(dateRetour).inDays;
  }
}