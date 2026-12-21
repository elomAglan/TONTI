# Changelog

Tous les changements notables de ce projet sont documentés dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), et ce projet suit les [Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

### Ajouté
- Garde d'authentification : les pages privées exigent une session ; un utilisateur connecté arrive directement sur le tableau de bord.
- Bouton de déconnexion sur le tableau de bord.
- Client HTTP unique (`createApiClient`) : jeton Bearer, déconnexion automatique sur 401, logs debug sans données sensibles.
- URL de l'API configurable à la compilation (`--dart-define=API_URL=...`).
- Validation des formulaires de création de tontine (montant, fréquence, amende) et des numéros togolais.
- Tests : services avec API simulée, client HTTP, modèles, garde de navigation, validation, écran de connexion.
- CI GitHub Actions (format, analyse, tests, build Android), Dependabot.
- README, LICENSE (MIT), CODE_OF_CONDUCT, CONTRIBUTING, SECURITY, CODEOWNERS, modèles de PR et d'issues.

### Corrigé
- L'identité de l'utilisateur connecté était codée en dur (`currentUserId: 1`) dans le routeur.
- Le jeton était aussi copié en clair dans `SharedPreferences`.
- La déconnexion ne vidait pas la session si le serveur ne répondait pas.
- L'application publiée ne pouvait pas accéder à Internet (permission absente du manifeste Android principal).
- La création de tontine plantait sur une saisie non numérique.
- Le tableau de bord plantait si l'API renvoyait les compteurs sous forme de texte.
- Fichiers qui ne compilaient pas (`fake_api_service.dart`, `member_card.dart`) et test par défaut de Flutter cassé.
- Navigation entre onglets (`push` remplacé par `go` pour changer d'onglet).
- API dépréciée `withOpacity` remplacée par `withValues`.

### Modifié
- Nom affiché de l'application : « TONTI » sur Android et iOS.
- HTTP en clair autorisé uniquement en debug.

### Supprimé
- Code mort : écran d'édition jamais utilisé, méthodes d'API non appelées, modèles `Group` et `Contribution` vides ou inutilisés, bouton « Oublié ? » sans action.
