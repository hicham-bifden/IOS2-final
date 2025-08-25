# DIAGRAMME BASE DE DONNÉES CORE DATA
## Basé sur le code réel du projet

---

## 🗄️ Structure des Entités

### Diagramme ER (Entity-Relationship)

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

### Diagramme de Classes

```mermaid
classDiagram
    class Dessert {
        +UUID id
        +String name
        +String type
        +Double price
        +String imageName
        +addToOrders(order)
        +removeFromOrders(order)
    }
    
    class Order {
        +UUID id
        +Date orderDate
        +Double totalAmount
        +addToDesserts(dessert)
        +removeFromDesserts(dessert)
    }
    
    Dessert "many" -- "many" Order : orders
```

### Architecture de l'Application (Basée sur le code réel)

```mermaid
graph TB
    A[Projet_etape_1App] --> B[ContentView]
    A --> C[DessertListView]
    
    B --> D[DataManager]
    C --> E[@FetchRequest]
    
    D --> F[Core Data Context]
    E --> F
    
    F --> G[Dessert Entity]
    F --> H[Order Entity]
    
    I[PersistenceController] --> F
    
    J[Tests Unitaires] --> D
    
    style A fill:#e1f5fe
    style B fill:#f3e5f5
    style C fill:#f3e5f5
    style D fill:#e8f5e8
    style E fill:#e8f5e8
    style F fill:#fff3e0
    style G fill:#fff3e0
    style H fill:#fff3e0
    style I fill:#fce4ec
    style J fill:#f1f8e9
```

### Flux de Données dans l'Application

```mermaid
sequenceDiagram
    participant User
    participant ContentView
    participant DataManager
    participant CoreData
    participant PersistenceController
    
    User->>ContentView: Ajouter au panier
    ContentView->>DataManager: addDessertToOrder()
    DataManager->>CoreData: Sauvegarder
    CoreData-->>DataManager: Confirmation
    DataManager-->>ContentView: Mise à jour
    ContentView-->>User: Panier mis à jour
    
    Note over ContentView,CoreData: Alternative avec @FetchRequest
    User->>ContentView: Consulter DessertListView
    ContentView->>CoreData: @FetchRequest automatique
    CoreData-->>ContentView: Données mises à jour
```

## 📊 Détails des Relations

### Relation Many-to-Many

```
Dessert ←→ Order
   ↑         ↑
   |         |
   └─────────┘
   orders  desserts
```

**Caractéristiques (basées sur le code) :**
- Un dessert peut être dans plusieurs commandes
- Une commande peut contenir plusieurs desserts
- Gestion automatique des relations bidirectionnelles
- Suppression en cascade configurée
- Calcul automatique du total des commandes

### Attributs et Types (Extraits du code)

| Entité | Attribut | Type | Contrainte | Valeur par défaut |
|--------|----------|------|------------|-------------------|
| **Dessert** | id | UUID | Primary Key | Généré automatiquement |
| | name | String | Optionnel | "" |
| | type | String | Optionnel | "" |
| | price | Double | Non-null | 0.0 |
| | imageName | String | Optionnel | "" |
| **Order** | id | UUID | Primary Key | Généré automatiquement |
| | orderDate | Date | Optionnel | nil |
| | totalAmount | Double | Non-null | 0.0 |

## 🔄 Opérations CRUD (Basées sur le code réel)

### Create (Créer)
```swift
// Dans DataManager.swift
func addDessert(name: String, type: String, price: Double, imageName: String) {
    let dessert = Dessert(context: context)
    dessert.id = UUID()
    dessert.name = name
    dessert.type = type
    dessert.price = price
    dessert.imageName = imageName
    
    save()
    loadDesserts()
}

// Dans DessertListView.swift avec @FetchRequest
private func addDessert() {
    let dessert = Dessert(context: viewContext)
    dessert.id = UUID()
    dessert.name = newDessertName
    dessert.price = price
    dessert.type = "Autre"
    dessert.imageName = "placeholder"
    
    saveContext()
}
```

### Read (Lire)
```swift
// Dans DataManager.swift
func loadDesserts() {
    let request: NSFetchRequest<Dessert> = Dessert.fetchRequest()
    do {
        desserts = try context.fetch(request)
    } catch {
        print("❌ Erreur lors du chargement des desserts: \(error)")
    }
}

// Dans DessertListView.swift avec @FetchRequest
@FetchRequest(
    entity: Dessert.entity(),
    sortDescriptors: [NSSortDescriptor(keyPath: \Dessert.name, ascending: true)]
)
private var desserts: FetchedResults<Dessert>
```

### Update (Mettre à jour)
```swift
// Dans DataManager.swift
func addDessertToOrder(_ dessert: Dessert) {
    if currentOrder == nil {
        createNewOrder()
    }
    
    guard let order = currentOrder else { return }
    
    if !(order.desserts?.contains(dessert) ?? false) {
        order.addToDesserts(dessert)
        order.totalAmount += dessert.price
        save()
        
        // Forcer SwiftUI à redessiner le panier
        currentOrder = currentOrder
    }
}
```

### Delete (Supprimer)
```swift
// Dans DataManager.swift
func deleteDessert(_ dessert: Dessert) {
    context.delete(dessert)
    save()
    loadDesserts()
}

// Dans DessertListView.swift
private func deleteDesserts(offsets: IndexSet) {
    for index in offsets {
        let dessert = desserts[index]
        viewContext.delete(dessert)
    }
    saveContext()
}
```

## 🏗️ Configuration Core Data (Basée sur le code)

### PersistenceController.swift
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
        
        // Configuration pour fusionner automatiquement les changements
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Erreur de sauvegarde: \(error)")
            }
        }
    }
}
```

### Injection des Dépendances
```swift
// Dans Projet_etape_1App.swift
ContentView()
    .environment(\.managedObjectContext, persistenceController.container.viewContext)
    .environmentObject(DataManager(context: persistenceController.container.viewContext))

// Dans DessertListView.swift
.environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
```

## 🧪 Tests de la Base de Données (Basés sur le code)

### Configuration des Tests
```swift
// Dans MyAppTests.swift
override func setUp() {
    super.setUp()
    
    // Container en mémoire pour les tests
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

### Scénarios de Test Implémentés
1. **Création d'entités** - Vérifier la persistance des desserts
2. **Relations** - Tester les liens entre desserts et commandes
3. **Validation des données** - Vérifier les noms, prix et types
4. **Gestion multiple** - Tester l'ajout de plusieurs desserts
5. **État initial** - Vérifier que la base est vide au début

## 📱 Fonctionnalités de l'Interface (Basées sur le code)

### ContentView.swift
- **Titre animé** : "Les desserts" avec animation d'apparition
- **Liste des desserts** : Affichage avec animations progressives
- **Gestion des images** : Support local et URLs distantes avec AsyncImage
- **Boutons d'action** : "Ajouter au panier" contextuels

### CartView.swift
- **Affichage du panier** : Nombre d'articles et liste des desserts
- **Boutons de suppression** : Avec animations de disparition
- **Calcul automatique** : Total mis à jour en temps réel
- **Confirmation de commande** : Bouton avec icône

### DessertListView.swift
- **@FetchRequest** : Accès direct aux données Core Data
- **Ajout dynamique** : Interface pour créer de nouveaux desserts
- **Suppression** : Swipe pour supprimer des desserts
- **Tri automatique** : Par nom en ordre alphabétique

## 📈 Avantages de cette Architecture

✅ **Double approche Core Data** - DataManager + @FetchRequest  
✅ **Tests unitaires complets** - Validation de toutes les fonctionnalités  
✅ **Interface utilisateur moderne** - Animations et transitions SwiftUI  
✅ **Gestion d'état robuste** - @State, @EnvironmentObject, @FetchRequest  
✅ **Séparation des responsabilités** - Architecture MVVM claire  
✅ **Performance optimisée** - Core Data avec contexte partagé  
✅ **Maintenance facilitée** - Code modulaire et testable  

---

*Diagrammes basés sur le code réel du projet iOS Étape 4 - Hicham Bifden*
