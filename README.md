# ProFinder

## Présentation du projet

ProFinder est une application développée avec Flutter permettant
de rechercher des professionnels et de gérer des réservations
de services depuis une interface simple et intuitive.

## Objectifs

- Faciliter la recherche de professionnels.
- Simplifier la réservation de services.
- Permettre la gestion des réservations et des favoris.
- Proposer une interface moderne et personnalisable.

## Fonctionnalités

- Page d'accueil avec catégories de services.
- Recherche de professionnels.
- Consultation des profils professionnels.
- Consultation des tarifs et des disponibilités.
- Création de réservations.
- Validation des formulaires.
- Modification et suppression des réservations.
- Annulation des réservations.
- Recherche, tri et filtrage des réservations.
- Gestion des professionnels favoris.
- Tableau de bord statistique.
- Paramètres utilisateur.
- Mode clair et mode sombre.
- Sauvegarde locale des données.

## Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'application |
| Dart | Langage de programmation |
| Material Design | Interface utilisateur |
| SharedPreferences | Stockage local |
| Git | Gestion des versions |
| GitHub | Hébergement du code source |
| Flutter Test | Tests automatisés |
| Visual Studio Code | Environnement de développement |

## Architecture du projet

    profinder/
    ├── lib/
    │   ├── models/
    │   ├── screens/
    │   ├── services/
    │   └── main.dart
    ├── test/
    ├── pubspec.yaml
    └── README.md

## Installation

Cloner le dépôt :

    git clone https://github.com/Nassimidir/profinder.git

Accéder au projet :

    cd profinder

Installer les dépendances :

    flutter pub get

Lancer l'application :

    flutter run -d chrome

## Tests automatisés

Exécuter les tests :

    flutter test test/profinder_services_test.dart

| Test | Résultat |
|---|---|
| Conversion JSON | Réussi |
| Sauvegarde des réservations | Réussi |
| Modification des réservations | Réussi |
| Annulation des réservations | Réussi |
| Suppression des réservations | Réussi |
| Gestion des favoris | Réussi |

Résultat obtenu : 6 tests réussis sur 6.

## Stockage des données

Les réservations, les favoris et les préférences utilisateur
sont enregistrés localement avec SharedPreferences.

## Limites et améliorations futures

- Intégration d'une base de données distante.
- Authentification des utilisateurs.
- Notifications de réservation.
- Géolocalisation des professionnels.
- Paiement en ligne.
- Communication avec de véritables prestataires.

## Auteur

- Nassim Idir
- Collège Boréal - Toronto
- Programme : TSIQ
- Cours : Développement d'applications
- Année : 2026

## Conclusion

Ce projet permet de mettre en pratique les connaissances
acquises en développement d'applications avec Flutter et Dart,
notamment la navigation, les formulaires, la gestion des données,
le stockage local et les tests automatisés.
