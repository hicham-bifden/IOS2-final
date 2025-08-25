import XCTest
import CoreData
@testable import Projet_etape_1

final class DataManagerTests: XCTestCase {

    var dataManager: DataManager!
    var persistentContainer: NSPersistentContainer!

    override func setUp() {
        super.setUp()

        // Création d'un container en mémoire pour les tests
        persistentContainer = NSPersistentContainer(name: "DessertApp")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]

        persistentContainer.loadPersistentStores { _, error in
            XCTAssertNil(error)
        }

        dataManager = DataManager(context: persistentContainer.viewContext)
    }

    override func tearDown() {
        dataManager = nil
        persistentContainer = nil
        super.tearDown()
    }

    // Test 1: Vérifier qu'il n'y a pas de desserts au début
    func testInitialDessertsCount() {
        // Alors : on vérifie qu'il n'y a pas de desserts au début
        XCTAssertEqual(dataManager.desserts.count, 0, "Il ne devrait pas y avoir de desserts au début")
    }

    // Test 2: Vérifier qu'on peut ajouter un dessert
    func testCanAddDessert() {
        // Quand : on ajoute un dessert
        dataManager.addDessert(name: "Gâteau", type: "Pâtisserie", price: 5.99, imageName: "gateau.png")
        
        // Alors : on vérifie qu'il y a maintenant 1 dessert
        XCTAssertTrue(dataManager.desserts.count > 0, "Il devrait y avoir au moins 1 dessert après l'ajout")
    }

    // Test 3: Vérifier que le nom du dessert est correct
    func testDessertNameIsCorrect() {
        // Quand : on ajoute un dessert avec un nom spécifique
        dataManager.addDessert(name: "Tiramisu", type: "Dessert italien", price: 8.50, imageName: "tiramisu.png")
        
        // Alors : on vérifie que le nom est correct
        XCTAssertNotNil(dataManager.desserts.first?.name, "Le nom du dessert ne devrait pas être nil")
        XCTAssertEqual(dataManager.desserts.first?.name, "Tiramisu", "Le nom du dessert devrait être 'Tiramisu'")
    }

    // Test 4: Vérifier que le prix est un nombre positif
    func testDessertPriceIsPositive() {
        // Quand : on ajoute un dessert avec un prix
        dataManager.addDessert(name: "Macaron", type: "Biscuit", price: 3.99, imageName: "macaron.png")
        
        // Alors : on vérifie que le prix est positif
        XCTAssertGreaterThan(dataManager.desserts.first?.price ?? 0, 0, "Le prix du dessert devrait être supérieur à 0")
    }

    // Test 5: Vérifier qu'on peut ajouter plusieurs desserts
    func testCanAddMultipleDesserts() {
        // Quand : on ajoute plusieurs desserts
        dataManager.addDessert(name: "Cookie", type: "Biscuit", price: 1.50, imageName: "cookie.png")
        dataManager.addDessert(name: "Donut", type: "Pâtisserie", price: 2.50, imageName: "donut.png")
        
        // Alors : on vérifie qu'il y a 2 desserts
        XCTAssertEqual(dataManager.desserts.count, 2, "Il devrait y avoir exactement 2 desserts")
        XCTAssertFalse(dataManager.desserts.isEmpty, "La liste des desserts ne devrait pas être vide")
    }
}
