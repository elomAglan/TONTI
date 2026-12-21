/// Validateurs des formulaires (retournent un message d'erreur, ou null si valide).
class Validators {
  const Validators._();

  /// Montant en F CFA : accepte "5000", "5 000" ou "5000,50".
  static double? parseAmount(String? input) {
    if (input == null) return null;
    return double.tryParse(input.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
  }

  static String? required(String? value) => (value == null || value.trim().isEmpty) ? 'Obligatoire' : null;

  /// Cotisation : nombre strictement positif.
  static String? positiveAmount(String? value) {
    if (required(value) != null) return 'Obligatoire';
    final amount = parseAmount(value);
    if (amount == null) return 'Montant invalide';
    if (amount <= 0) return 'Doit être supérieur à 0';
    return null;
  }

  /// Amende : vide (= 0) ou nombre positif ou nul.
  static String? optionalAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final amount = parseAmount(value);
    if (amount == null) return 'Montant invalide';
    if (amount < 0) return 'Ne peut pas être négatif';
    return null;
  }

  /// Fréquence des tours : nombre entier de jours, entre 1 et 365.
  static String? frequencyDays(String? value) {
    if (required(value) != null) return 'Obligatoire';
    final days = int.tryParse(value!.trim());
    if (days == null) return 'Nombre de jours invalide';
    if (days < 1 || days > 365) return 'Entre 1 et 365 jours';
    return null;
  }
}
