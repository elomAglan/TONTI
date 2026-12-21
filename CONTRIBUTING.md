# Guide de contribution

Merci de votre intérêt pour **TONTI** ! Ce document décrit la marche à suivre pour contribuer à l'application mobile.

## Prérequis

- Flutter 3.38+ (Dart 3.10+) — `flutter doctor` doit être vert pour la plateforme ciblée
- L'API Laravel TONTI lancée en local (voir le README)

## Démarrage rapide

```bash
# 1. Forkez le dépôt puis clonez votre fork
git clone https://github.com/VOTRE_PSEUDO/TONTI.git
cd TONTI

# 2. Installez les dépendances
flutter pub get

# 3. Lancez l'application (émulateur Android + API locale)
flutter run
# Autre URL d'API : flutter run --dart-define=API_URL=http://192.168.1.20:8000/api
```

## Convention de commits

Ce projet suit les [Conventional Commits](https://www.conventionalcommits.org/) :

| Type | Usage |
|------|-------|
| `feat` | Nouvelle fonctionnalité |
| `fix` | Correction de bug |
| `docs` | Documentation uniquement |
| `style` | Mise en forme, sans changement de comportement |
| `refactor` | Refactorisation sans changement de comportement |
| `perf` | Amélioration de performance |
| `test` | Ajout ou correction de tests |
| `chore` | Maintenance (dépendances, configuration) |
| `ci` | Workflows GitHub Actions |

Exemples :

```text
feat(groups): allow editing the late fee
fix(auth): clear the session when the API returns 401
test(services): cover the payment recording
```

## Workflow

1. Créez une branche à partir de `master` : `git checkout -b feat/ma-fonctionnalite`
2. Développez votre changement.
3. Vérifiez-le localement, comme la CI :
   ```bash
   dart format --set-exit-if-changed lib test
   flutter analyze
   flutter test
   ```
4. Ouvrez une Pull Request vers `master` en remplissant le modèle.
5. Attendez que la CI soit verte avant la fusion.

## Standards de qualité

- **Analyse** : `flutter analyze` sans erreur ni avertissement.
- **Tests** : toute logique (services, modèles, validation) s'accompagne d'un test dans `test/`. Les services se testent avec l'API simulée de `test/helpers.dart`, sans réseau.
- **Appels API** : passez toujours par `createApiClient()` (jeton, 401, logs). Ne créez pas de `Dio` à la main dans un écran.
- **Session** : le jeton ne s'écrit que via `session` (`lib/core/session.dart`), jamais dans `SharedPreferences`.
- **Écrans** : vérifiez `mounted` avant d'utiliser `context` ou `setState` après un `await`.
- **Saisies** : numéros via `TogoPhone`, montants via `Validators` : pas de `int.parse` sur une saisie brute.

## Licence

En contribuant, vous acceptez que vos contributions soient publiées sous licence MIT (voir [LICENSE](./LICENSE)).
