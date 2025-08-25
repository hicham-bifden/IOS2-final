import CoreData
import Foundation

// Hicham Bifden
class DataManager: ObservableObject {
    private let context: NSManagedObjectContext
    
    @Published var desserts: [Dessert] = []
    @Published var currentOrder: Order?
    
    init(context: NSManagedObjectContext) {
        self.context = context
        loadDesserts()
        createOrLoadCurrentOrder()
    }
    
    // MARK: - Gestion des Desserts
    
    func loadDesserts() {
        let request: NSFetchRequest<Dessert> = Dessert.fetchRequest()
        
        do {
            desserts = try context.fetch(request)
        } catch {
            print("❌ Erreur lors du chargement des desserts: \(error)")
        }
    }
    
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
    
    func deleteDessert(_ dessert: Dessert) {
        context.delete(dessert)
        save()
        loadDesserts()
    }
    
    // MARK: - Gestion des Commandes
    
    func createOrLoadCurrentOrder() {
        // Charger la dernière commande en cours
        let request: NSFetchRequest<Order> = Order.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Order.orderDate, ascending: false)]
        request.fetchLimit = 1
        
        do {
            if let order = try context.fetch(request).first {
                currentOrder = order
            } else {
                createNewOrder()
            }
        } catch {
            print("❌ Erreur lors du chargement de la commande: \(error)")
            createNewOrder()
        }
    }
    
    private func createNewOrder() {
        let order = Order(context: context)
        order.id = UUID()
        order.orderDate = Date()
        order.totalAmount = 0.0
        currentOrder = order
        save()
    }
    
    func addDessertToOrder(_ dessert: Dessert) {
        if currentOrder == nil {
            createNewOrder()
        }
        
        guard let order = currentOrder else { return }
        
        if !(order.desserts?.contains(dessert) ?? false) {
            order.addToDesserts(dessert)
            order.totalAmount += dessert.price
            save()
            
            // ⚡ Forcer SwiftUI à redessiner le panier
            currentOrder = currentOrder
        }
    }

    func removeDessertFromOrder(_ dessert: Dessert) {
        guard let order = currentOrder else { return }
        
        if order.desserts?.contains(dessert) ?? false {
            order.removeFromDesserts(dessert)
            order.totalAmount -= dessert.price
            print("🗑 Dessert supprimé : \(dessert.name ?? "Inconnu")")
            save()
        }
    }
    
    func clearOrder() {
        guard let order = currentOrder else { return }
        
        order.removeFromDesserts(order.desserts ?? NSSet())
        order.totalAmount = 0.0
        save()
    }
    
    func confirmOrder() {
        guard let order = currentOrder else { return }
        
        print("🎉 Commande confirmée avec \(order.desserts?.count ?? 0) articles, total : \(order.totalAmount)$")
        
        // Créer une nouvelle commande vide pour continuer
        createNewOrder()
    }
    
    // MARK: - Utilitaires
    
    private func save() {
        do {
            try context.save()
        } catch {
            print("❌ Erreur de sauvegarde: \(error)")
        }
    }
    
    // MARK: - Données d'exemple
    
    func loadSampleData() {
        // Vérifier si des données existent déjà
        if !desserts.isEmpty { return }
        
        let sampleDesserts = [
            ("Baklava", "Pâtisserie orientale", 8.99, "image-baklava-mobile"),
            ("Brownie", "Gâteau au chocolat", 6.99, "image-brownie-mobile"),
            ("Macaron", "Biscuit français", 4.99, "image-macaron-mobile"),
            ("Tiramisu", "Dessert italien", 9.99, "image-tiramisu-mobile"),
            ("Crème Brûlée", "Crème française", 7.99, "image-creme-brulee-mobile"),
            ("Waffle", "Gaufre belge", 5.99, "image-waffle-mobile")
        ]
        
        for (name, type, price, imageName) in sampleDesserts {
            addDessert(name: name, type: type, price: price, imageName: imageName)
        }
    }
}
