## Description

Décrivez brièvement les changements et leur raison.

## Type de changement

- [ ] Correction de bug (`fix`)
- [ ] Nouvelle fonctionnalité (`feat`)
- [ ] Refactorisation (`refactor`)
- [ ] Performance (`perf`)
- [ ] Documentation (`docs`)
- [ ] CI / maintenance (`ci`, `chore`)

## Vérifications

- [ ] `dart format lib test` : code formaté
- [ ] `flutter analyze` : aucun problème
- [ ] `flutter test` : tous les tests passent (et nouveaux tests si la logique change)
- [ ] Testé sur un appareil ou un émulateur (Android et/ou iOS)

## Checklist

- [ ] Appels API via `createApiClient()`, jeton via `session` uniquement
- [ ] `mounted` vérifié avant d'utiliser `context` après un `await`
- [ ] Aucune URL, clé ou donnée personnelle en dur
- [ ] README / CHANGELOG mis à jour si nécessaire

## Captures d'écran

Pour tout changement visuel, ajoutez un avant / après.
