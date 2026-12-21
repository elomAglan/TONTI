# Politique de sécurité

TONTI gère de l'argent et des numéros de téléphone : les problèmes de sécurité sont traités en priorité.

## Versions supportées

| Version | Supportée ? |
|---------|-------------|
| `master` | ✅ Oui |
| Autres branches | ❌ Non |

## Signaler une vulnérabilité

Merci de ne **pas** ouvrir d'issue publique pour une vulnérabilité.

Utilisez l'onglet **Security**, puis **Advisories** et **Report a vulnerability** de GitHub, ou écrivez à **[Aglanelom0@gmail.com](mailto:Aglanelom0@gmail.com)**.

Incluez dans votre rapport :

- une description de la vulnérabilité ;
- les étapes pour la reproduire (appareil, version d'Android ou d'iOS) ;
- l'impact potentiel (accès à la tontine d'un autre, jeton exposé, etc.) ;
- une proposition de correctif si vous en avez une.

Nous accusons réception sous **72 heures** et vous tenons informé de l'avancement du correctif.

## Mesures en place (application mobile)

- Jeton Sanctum stocké dans le stockage chiffré du système (Keychain, Keystore), jamais en clair.
- Pages privées protégées par une garde de navigation ; session effacée à la déconnexion, même hors ligne, et sur toute réponse 401.
- HTTP en clair autorisé uniquement en debug ; l'API de production doit être en HTTPS.
- Logs réseau limités au mode debug, sans corps de requête (mots de passe, numéros).
- Aucune clé ni secret dans le code ; l'URL de l'API est fournie à la compilation.

> Les droits (qui peut démarrer une tontine, valider un paiement, remettre le pot) sont vérifiés par l'API. L'application ne fait qu'afficher les actions autorisées.
