TONTI - Application de Gestion de TontinesTONTI est une application mobile moderne conçue pour digitaliser et sécuriser la gestion des tontines au Togo. Elle permet de créer des groupes, de suivre les cotisations en temps réel et d'analyser les performances de recouvrement.✨ FonctionnalitésAuthentification sécurisée : Connexion par numéro de téléphone (optimisé pour le Togo +228).Tableau de bord intelligent : Vue d'ensemble sur le taux de recouvrement et les montants à percevoir.Gestion des Groupes : Création de tontines avec paramètres personnalisés (montant par tête, fréquence, amende).Rapports Analytiques : Visualisation des données via des graphiques circulaires dynamiques.Historique des transactions : Suivi complet de chaque tour de tontine.🛠️ Stack TechniqueFrontend (Mobile)Framework : FlutterNavigation : GoRouter (StatefulShellRoute pour la NavBar)État : ProviderGraphiques : fl_chartRéseau : DioBackend (API)Framework : Laravel (PHP)Base de données : MySQLAuthentification : Sanctum (Tokens)🚀 Installation & Lancement1. PrérequisFlutter SDK (v3.10.8+)PHP 8.1+ & ComposerUn serveur local (XAMPP, Laragon ou Docker)2. Configuration du BackendBash# Aller dans le dossier backend
cd tonti-api

# Installer les dépendances
composer install

# Configurer le .env (BDD, APP_URL)
cp .env.example .env

# Lancer les migrations
php artisan migrate
3. Configuration du FrontendBash# Aller dans le dossier flutter
   cd tontine_app

# Récupérer les packages
flutter pub get

# Lancer l'application
flutter run
 Aperçu de l'InterfaceCréation de GroupeRapports & Stats🏗️ Architecture du Projetlib/models/ : Modèles de données (Tontine, User, etc.).lib/screens/ : Écrans principaux (Home, Login, Reports).lib/services/ : Logique de communication avec l'API (Dio).lib/widgets/ : Composants UI réutilisables.
