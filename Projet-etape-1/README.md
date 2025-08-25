# Application Desserts avec Core Data

## Description
Cette application iOS utilise Core Data pour gérer une liste de desserts et un système de panier d'achat. Elle est conçue pour être simple et facile à comprendre.

## Architecture Core Data

### Entités

#### 1. Entité `Dessert`
- **Attributs :**
  - `id` : UUID unique pour identifier chaque dessert
  - `name` : Nom du dessert
  - `type` : Catégorie/type du dessert
  - `price` : Prix du dessert
  - `imageName` : Nom de l'image ou URL
- **Relations :**
  - `orders` : Relation many-to-many avec les commandes

#### 2. Entité `Order`
- **Attributs :**
  - `id` : UUID unique pour identifier chaque commande
  - `orderDate` : Date de la commande
  - `totalAmount` : Montant total de la commande
- **Relations :**
  - `desserts` : Relation many-to-many avec les desserts

### Structure des fichiers

1. **`DessertApp.xcdatamodeld`** : Modèle de données Core Data
2. **`PersistenceController.swift`** : Gestionnaire de persistance Core Data
3. **`DataManager.swift`** : Gestionnaire de données qui utilise Core Data
4. **`ContentView.swift`** : Interface utilisateur principale
5. **`Projet_etape_1App.swift`** : Point d'entrée de l'application

## Fonctionnalités

### Gestion des Desserts
- Affichage de la liste des desserts
- Chargement automatique des données d'exemple au premier lancement
- Images locales et support des URLs

### Gestion du Panier
- Ajout de desserts au panier
- Suppression de desserts du panier
- Calcul automatique du total
- Confirmation de commande

### Persistance des Données
- Sauvegarde automatique dans Core Data
- Chargement des données au démarrage
- Gestion des relations entre entités

## Comment ça fonctionne

1. **Au démarrage** : L'application charge le contexte Core Data et crée une instance de `DataManager`
2. **Chargement des données** : Si aucun dessert n'existe, l'application charge des données d'exemple
3. **Gestion du panier** : Chaque action (ajout/suppression) est automatiquement sauvegardée
4. **Persistance** : Toutes les données sont sauvegardées localement sur l'appareil

## Avantages de Core Data

- **Simplicité** : Code simple et facile à comprendre
- **Performance** : Gestion efficace de la mémoire et des requêtes
- **Persistance** : Données sauvegardées automatiquement
- **Relations** : Gestion facile des relations entre entités
- **Intégration iOS** : Parfaitement intégré avec SwiftUI

## Utilisation

1. Lancer l'application
2. Les desserts s'affichent automatiquement
3. Cliquer sur "Ajouter au panier" pour ajouter un dessert
4. Utiliser le bouton de suppression pour retirer un dessert du panier
5. Confirmer la commande pour vider le panier

L'application est conçue pour être un exemple simple et éducatif de l'utilisation de Core Data dans une application iOS.
