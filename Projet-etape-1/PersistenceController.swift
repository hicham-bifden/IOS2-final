import CoreData

struct PersistenceController {
    // Instance partagée pour l'application
    static let shared = PersistenceController()
    
    // Container Core Data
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
    
    // Fonction pour sauvegarder le contexte
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Erreur de sauvegarde: \(error.localizedDescription)")
            }
        }
    }
}
