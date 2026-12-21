# TONTI — Gestion de tontines

[![CI](https://github.com/elomAglan/TONTI/actions/workflows/ci.yml/badge.svg)](https://github.com/elomAglan/TONTI/actions/workflows/ci.yml)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](./LICENSE)

Application mobile **Flutter** pour digitaliser la gestion des tontines au Togo : création de groupes, suivi des cotisations à chaque tour, remise du pot au bénéficiaire et historique des opérations.

Cette application est le client mobile d'une **API Laravel** (Sanctum, MySQL) qui vit dans un dépôt séparé.

## Fonctionnalités

- **Connexion par numéro de téléphone** togolais (+228) et mot de passe.
- **Tableau de bord** : montant à percevoir, taux de recouvrement, alertes de retard, tontines récentes.
- **Création de tontine** : cotisation par tête, fréquence des tours (jours), amende de retard, puis ajout des membres par numéro.
- **Pilotage par le créateur** : démarrage (tirage de l'ordre de passage), validation des cotisations, remise du pot et passage au tour suivant.
- **Historique** de chaque tontine : cotisations, remises, amendes.
- **Contacts** : les membres de vos tontines, avec recherche.
- **Rapports** : statistiques de recouvrement en graphiques.

## Stack

| Domaine | Outils |
|---|---|
| Framework | Flutter 3 (Dart 3), Material 3 |
| Navigation | go_router (`StatefulShellRoute` pour la barre de navigation), garde d'authentification |
| Réseau | Dio, client unique avec jeton Bearer et gestion de la session expirée (401) |
| Session | flutter_secure_storage (Keychain iOS, Keystore Android) |
| Graphiques | fl_chart |
| Qualité | `flutter analyze` (flutter_lints), `flutter test`, GitHub Actions |

## Démarrage

Prérequis : **Flutter 3.38+** (Dart 3.10+) et l'API Laravel TONTI lancée en local.

```bash
flutter pub get
flutter run                      # API locale : http://10.0.2.2:8000/api (émulateur Android)
```

L'URL de l'API se choisit à la compilation :

```bash
# Appareil physique sur le même réseau que l'API
flutter run --dart-define=API_URL=http://192.168.1.20:8000/api

# Build de production (HTTPS obligatoire en release)
flutter build apk --release --dart-define=API_URL=https://api.mon-domaine.com/api
```

> En release, Android refuse le HTTP en clair : l'API doit être servie en **HTTPS**. Le HTTP n'est autorisé qu'en debug, pour l'API locale.

## Commandes

| Commande | Rôle |
|---|---|
| `flutter analyze` | Analyse statique (lints) |
| `flutter test` | Tests unitaires et de widgets |
| `flutter test --coverage` | Tests avec couverture (`coverage/lcov.info`) |
| `dart format lib test` | Formatage du code |

## Architecture

```
lib/
├── main.dart              # Thème, branchement du routeur et de la gestion des 401
├── core/
│   ├── app_router.dart    # Routes go_router + garde d'authentification (authRedirect)
│   ├── api_client.dart    # Client Dio partagé : jeton Bearer, session expirée, logs debug
│   ├── session.dart       # Session chiffrée (jeton Sanctum + utilisateur)
│   ├── config.dart        # URL de l'API (--dart-define=API_URL)
│   ├── phone.dart         # Numéros togolais (+228, 8 chiffres)
│   └── validators.dart    # Validation des formulaires (montants, fréquence)
├── models/                # Tontine, Member (lecture du JSON Laravel)
├── services/              # Appels API : auth, tontines, tableau de bord, historique, contacts
├── screens/               # Écrans (accueil, groupes, détail, création, historique…)
└── widgets/               # Barre de navigation
test/                      # Tests (services avec API simulée, modèles, routeur, écrans)
```

### Sécurité

- Le jeton Sanctum est stocké **uniquement** dans le stockage chiffré du téléphone, jamais dans `SharedPreferences`.
- Toutes les pages, sauf l'accueil, la connexion et l'inscription, exigent une session (`authRedirect`).
- Une réponse **401** de l'API efface la session et renvoie vers la connexion.
- Les logs réseau (debug uniquement) n'affichent ni les mots de passe ni les numéros.
- Seul le créateur d'une tontine voit les actions de pilotage ; l'API reste la seule à faire foi.

## Contribuer

Lisez le [guide de contribution](./CONTRIBUTING.md) et la [charte de bonne conduite](./CODE_OF_CONDUCT.md). Les changements notables sont listés dans le [CHANGELOG](./CHANGELOG.md). Pour une faille de sécurité, suivez la [politique de sécurité](./SECURITY.md).

## Licence

[MIT](./LICENSE) © Elom AGLAN

## Contact

- Portfolio : [aglanelom.xyz](https://www.aglanelom.xyz/)
- Email : [Aglanelom0@gmail.com](mailto:Aglanelom0@gmail.com)
