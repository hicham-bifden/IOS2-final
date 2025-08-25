//
//  Projet_etape_1App.swift
//  Projet-etape-1
//
//  Created by HICHAM BIFDEN on 2025-06-24.
//

import SwiftUI

@main
struct Projet_etape_1App: App {
    // Contrôleur de persistance Core Data
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(DataManager(context: persistenceController.container.viewContext))
        }
    }
}
