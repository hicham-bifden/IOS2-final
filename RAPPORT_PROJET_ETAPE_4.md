# RAPPORT PROJET ÉTAPE 4
## Application iOS de Gestion de Desserts avec Core Data

---

### 📋 INFORMATIONS GÉNÉRALES

**Nom de l'étudiant :** HICHAM BIFDEN  
**Date :** 21 août 2025  
**Formation :** Développement d'Applications iOS - Ahuntsic  
**Session :** 4  
**Date de création du projet :** 24 juin 2025  

---

### 🎯 THÈME DE L'APPLICATION

**Application de Gestion de Desserts et Panier d'Achat**

Cette application iOS permet aux utilisateurs de :
- Consulter une liste de desserts avec leurs informations détaillées (nom, type, prix, image)
- Ajouter/supprimer des desserts dans un panier d'achat interactif
- Gérer des commandes avec calcul automatique des totaux
- Bénéficier d'une interface utilisateur moderne avec animations SwiftUI
- Utiliser deux approches différentes pour l'affichage des données (DataManager et @FetchRequest)

**URL Frontend Mentor Project :** [Lien vers le projet de référence](https://www.frontendmentor.io/challenges)

---

### 🏗️ PRÉSENTATION DE L'APPLICATION

#### Architecture Générale
L'application suit une architecture **MVVM (Model-View-ViewModel)** avec SwiftUI et Core Data, offrant deux approches complémentaires :

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   SwiftUI Views │    │  DataManager    │    │   Core Data     │
│   (Interface)   │◄──►│  (ViewModel)    │◄──►│   (Modèle)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

#### Composants Principaux

1. **ContentView.swift** - Interface principale avec liste des desserts et panier
2. **DessertListView.swift** - Vue alternative utilisant @FetchRequest
3. **DataManager.swift** - Gestionnaire de données et logique métier
4. **PersistenceController.swift** - Configuration et gestion Core Data
5. **Projet_etape_1App.swift** - Point d'entrée avec injection des dépendances

#### Fonctionnalités Clés

- ✅ **Gestion des Desserts** : Affichage, ajout dynamique, suppression
- ✅ **Système de Panier** : Ajout/suppression avec animations et calcul automatique
- ✅ **Double Approche** : DataManager + @FetchRequest pour démontrer la flexibilité
- ✅ **Interface Utilisateur** : Design moderne avec animations et transitions
- ✅ **Gestion des Images** : Support local et URLs distantes avec AsyncImage
- ✅ **Persistance des Données** : Sauvegarde automatique dans Core Data

#### Caractéristiques Techniques

**SwiftUI Features :**
- Animations personnalisées avec délais progressifs
- Gestion d'état avec @State et @EnvironmentObject
- Composants réutilisables (DessertRow, CartView)
- Navigation et gestion des vues

**Core Data Integration :**
- Deux approches : DataManager personnalisé et @FetchRequest natif
- Gestion automatique des relations many-to-many
- Sauvegarde automatique des modifications
- Contexte partagé entre toutes les vues

---

### 🗄️ PRÉSENTATION DE LA BASE DE DONNÉES LOCALE (Core Data)

#### Diagramme des Entités

```mermaid
erDiagram
    Dessert {
        UUID id PK
        String name
        String type
        Double price
        String imageName
    }
    
    Order {
        UUID id PK
        Date orderDate
        Double totalAmount
    }
    
    Dessert ||--o{ Order : "orders"
    Order ||--o{ Dessert : "desserts"
```

#### Structure Détaillée

##### Entité `Dessert`
| Attribut | Type | Description | Contrainte | Valeur par défaut |
|----------|------|-------------|------------|-------------------|
| `id` | UUID | Identifiant unique | Primary Key, Non-null | Généré automatiquement |
| `name` | String | Nom du dessert | Optionnel | "" |
| `type` | String | Catégorie du dessert | Optionnel | "" |
| `price` | Double | Prix en dollars | Non-null | 0.0 |
| `imageName` | String | Nom/URL de l'image | Optionnel | "" |

**Relations :**
- `orders` : Relation many-to-many avec Order (inverse: desserts)

##### Entité `Order`
| Attribut | Type | Description | Contrainte | Valeur par défaut |
|----------|------|-------------|------------|-------------------|
| `id` | UUID | Identifiant unique | Primary Key, Non-null | Généré automatiquement |
| `orderDate` | Date | Date de la commande | Optionnel | nil |
| `totalAmount` | Double | Montant total | Non-null | 0.0 |

**Relations :**
- `desserts` : Relation many-to-many avec Dessert (inverse: orders)

#### Configuration Core Data

**PersistenceController.swift :**
```swift
struct PersistenceController {
    static let shared = PersistenceController()
    let container: NSPersistentContainer
    
    init() {
        container = NSPersistentContainer(name: "DessertApp")
        container.loadPersistentStores { description, error in
            if let error = error {
                print("Erreur Core Data: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
```

**Injection des Dépendances :**
```swift
ContentView()
    .environment(\.managedObjectContext, persistenceController.container.viewContext)
    .environmentObject(DataManager(context: persistenceController.container.viewContext))
```

#### Deux Approches d'Accès aux Données

**1. DataManager (Approche personnalisée) :**
```swift
// Dans ContentView
@EnvironmentObject var dataManager: DataManager

// Utilisation
ForEach(dataManager.desserts) { dessert in
    DessertRow(dessert: dessert)
}
```

**2. @FetchRequest (Approche native SwiftUI) :**
```swift
// Dans DessertListView
@FetchRequest(
    entity: Dessert.entity(),
    sortDescriptors: [NSSortDescriptor(keyPath: \Dessert.name, ascending: true)]
)
private var desserts: FetchedResults<Dessert>
```

#### Avantages de Core Data

1. **Performance** : Gestion optimisée de la mémoire et des requêtes
2. **Persistance** : Sauvegarde automatique des données
3. **Relations** : Gestion native des relations many-to-many
4. **Intégration iOS** : Parfaitement intégré avec SwiftUI
5. **Flexibilité** : Support de multiples approches d'accès aux données
6. **Migration** : Support des évolutions du modèle de données

---

### 🧪 PRÉSENTATION DES TESTS UNITAIRES

#### Structure des Tests

La suite de tests est organisée dans la classe `DataManagerTests` et couvre les fonctionnalités essentielles du `DataManager` avec une configuration de test en mémoire.

#### Tests Implémentés

| Test | Assertion | Objectif | Temps d'exécution |
|------|-----------|----------|-------------------|
| `testInitialDessertsCount()` | `XCTAssertEqual` | Vérifier l'état initial vide | 0.001s |
| `testCanAddDessert()` | `XCTAssertTrue` | Tester l'ajout basique d'un dessert | 0.007s |
| `testDessertNameIsCorrect()` | `XCTAssertNotNil` + `XCTAssertEqual` | Valider la persistance des données | 0.046s |
| `testDessertPriceIsPositive()` | `XCTAssertGreaterThan` | Tester la logique métier des prix | 0.024s |
| `testCanAddMultipleDesserts()` | `XCTAssertEqual` + `XCTAssertFalse` | Gestion de plusieurs desserts | 0.002s |

#### Types d'Assertions Utilisées

1. **`XCTAssertEqual`** - Vérification d'égalité exacte
2. **`XCTAssertTrue`** - Vérification de condition vraie
3. **`XCTAssertNotNil`** - Vérification de valeur non-null
4. **`XCTAssertGreaterThan`** - Vérification de comparaison numérique
5. **`XCTAssertFalse`** - Vérification de condition fausse

#### Configuration des Tests

```swift
override func setUp() {
    super.setUp()
    
    // Container en mémoire pour les tests (pas de persistance sur disque)
    persistentContainer = NSPersistentContainer(name: "DessertApp")
    let description = NSPersistentStoreDescription()
    description.type = NSInMemoryStoreType
    persistentContainer.persistentStoreDescriptions = [description]
    
    persistentContainer.loadPersistentStores { _, error in
        XCTAssertNil(error)
    }
    
    dataManager = DataManager(context: persistentContainer.viewContext)
}
```

**Avantages de cette configuration :**
- Tests isolés et reproductibles
- Pas de pollution de la base de données réelle
- Exécution rapide des tests
- Nettoyage automatique entre chaque test

#### Exemple de Test Détaillé

```swift
func testDessertNameIsCorrect() {
    // ARRANGE : Préparation des données de test
    dataManager.addDessert(name: "Tiramisu", type: "Dessert italien", 
                           price: 8.50, imageName: "tiramisu.png")
    
    // ACT : Exécution de l'action à tester
    // (déjà fait dans l'arrange)
    
    // ASSERT : Vérification des résultats
    XCTAssertNotNil(dataManager.desserts.first?.name, 
                    "Le nom du dessert ne devrait pas être nil")
    XCTAssertEqual(dataManager.desserts.first?.name, "Tiramisu", 
                   "Le nom du dessert devrait être 'Tiramisu'")
}
```

#### Intérêt des Tests Unitaires

##### 1. **Validation du Code**
- Vérification que chaque fonction fait ce qu'elle doit faire
- Détection précoce des bugs et erreurs de logique
- Validation de la persistance des données Core Data

##### 2. **Documentation Vivante**
- Les tests servent d'exemples d'utilisation du code
- Clarification du comportement attendu des fonctions
- Documentation des cas d'usage du DataManager

##### 3. **Refactoring Sécurisé**
- Modification du code en toute confiance
- Vérification que les changements n'ont pas cassé l'existant
- Support de l'évolution de l'architecture

##### 4. **Qualité du Code**
- Encouragement à écrire du code testable
- Amélioration de la structure et de la modularité
- Validation de la séparation des responsabilités

##### 5. **Développement Agile**
- Tests rapides et automatisés
- Intégration continue facilitée
- Détection immédiate des régressions

##### 6. **Validation Core Data**
- Test de la persistance des entités
- Validation des relations entre entités
- Vérification de la cohérence des données

---

### 📱 FONCTIONNALITÉS DÉTAILLÉES DE L'APPLICATION

#### Interface Utilisateur

**ContentView.swift - Interface Principale :**
- Titre animé "Les desserts"
- Liste des desserts avec animations progressives
- Gestion des images (locales et distantes)
- Boutons d'action contextuels

**CartView.swift - Panier d'Achat :**
- Affichage du nombre d'articles
- Liste des desserts dans le panier
- Boutons de suppression avec animations
- Calcul automatique du total
- Bouton de confirmation de commande

**DessertListView.swift - Vue Alternative :**
- Utilisation de @FetchRequest pour l'accès aux données
- Interface d'ajout dynamique de desserts
- Suppression avec swipe
- Tri automatique par nom

#### Gestion des Données

**DataManager.swift :**
- Gestion centralisée des desserts et commandes
- Méthodes CRUD complètes
- Gestion automatique des relations
- Sauvegarde automatique des modifications

**PersistenceController.swift :**
- Configuration du stack Core Data
- Gestion des erreurs de persistance
- Fusion automatique des changements
- Instance partagée pour l'application

---

### 🚀 CONCLUSION

Cette application démontre une maîtrise complète des concepts iOS modernes :

- **SwiftUI** pour une interface utilisateur réactive et moderne avec animations
- **Core Data** pour une gestion efficace des données locales avec deux approches complémentaires
- **Architecture MVVM** pour une séparation claire des responsabilités
- **Tests unitaires** pour garantir la qualité et la fiabilité du code
- **Gestion des états** avec @State, @EnvironmentObject et @FetchRequest

Le projet illustre parfaitement l'utilisation des technologies iOS dans un contexte réel, avec une attention particulière portée à :
- La qualité du code et la maintenabilité
- L'expérience utilisateur et les animations
- La flexibilité d'architecture (double approche Core Data)
- La robustesse (tests unitaires complets)

---

### 📚 RESSOURCES ET RÉFÉRENCES

- [Documentation Apple Core Data](https://developer.apple.com/documentation/coredata)
- [Guide SwiftUI](https://developer.apple.com/tutorials/swiftui)
- [Tests unitaires iOS](https://developer.apple.com/documentation/xctest)
- [Architecture MVVM](https://developer.apple.com/documentation/swiftui/managing-model-data-in-your-app)
- [@FetchRequest Documentation](https://developer.apple.com/documentation/swiftui/fetchrequest)

---

*Rapport généré le 21 août 2025 - Projet iOS Étape 4 - Basé sur le code réel du projet*
