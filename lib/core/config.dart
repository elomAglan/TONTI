/// Configuration de l'application, fixée à la compilation.
///
/// L'URL de l'API se passe avec `--dart-define` :
/// ```
/// flutter run --dart-define=API_URL=https://api.mon-domaine.com/api
/// ```
/// Par défaut : l'API Laravel locale vue depuis l'émulateur Android
/// (10.0.2.2 = localhost de la machine hôte).
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000/api');

  /// Indicatif téléphonique du Togo, ajouté devant les numéros saisis.
  static const String phonePrefix = '+228';
}
