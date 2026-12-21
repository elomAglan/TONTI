import 'config.dart';

/// Numéros de téléphone togolais : 8 chiffres saisis, envoyés avec +228.
class TogoPhone {
  const TogoPhone._();

  static final RegExp _eightDigits = RegExp(r'^\d{8}$');

  /// Retire espaces, points et tirets ("90 00-00.00" -> "90000000").
  static String normalize(String input) => input.replaceAll(RegExp(r'[\s.\-]'), '');

  /// Vrai si la saisie correspond à un numéro local valide (8 chiffres).
  static bool isValidLocal(String input) => _eightDigits.hasMatch(normalize(input));

  /// Numéro complet au format international ("+22890000000").
  static String toInternational(String input) => '${AppConfig.phonePrefix}${normalize(input)}';
}
