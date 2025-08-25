//  DessertListView.swift
//  Projet-etape-1
//
//  Exemple de liste avec @FetchRequest pour démontrer l'intégration Core Data + SwiftUI

import SwiftUI
import CoreData

struct DessertListView: View {
    // Récupérer le contexte Core Data depuis l’environnement
    @Environment(\.managedObjectContext) private var viewContext

    // Utilisation de @FetchRequest
    @FetchRequest(
        entity: Dessert.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Dessert.name, ascending: true)]
    )
    private var desserts: FetchedResults<Dessert>

    @State private var newDessertName: String = ""
    @State private var newDessertPrice: String = ""

    var body: some View {
        NavigationView {
            VStack {
                // Champ pour ajouter un dessert
                HStack {
                    TextField("Nom du dessert", text: $newDessertName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 180)

                    TextField("Prix", text: $newDessertPrice)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 80)
                        .keyboardType(.decimalPad)

                    Button("Ajouter") {
                        addDessert()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()

                // Liste des desserts
                List {
                    ForEach(desserts) { dessert in
                        VStack(alignment: .leading) {
                            Text(dessert.name ?? "Sans nom")
                                .font(.headline)
                            Text(String(format: "$%.2f", dessert.price))
                                .foregroundColor(.secondary)
                        }
                    }
                    .onDelete(perform: deleteDesserts)
                }
            }
            .navigationTitle("Desserts (FetchRequest)")
        }
    }

    // MARK: - Fonctions Core Data

    private func addDessert() {
        guard !newDessertName.isEmpty,
              let price = Double(newDessertPrice) else { return }

        let dessert = Dessert(context: viewContext)
        dessert.id = UUID()
        dessert.name = newDessertName
        dessert.price = price
        dessert.type = "Autre"
        dessert.imageName = "placeholder"

        saveContext()

        newDessertName = ""
        newDessertPrice = ""
    }

    private func deleteDesserts(offsets: IndexSet) {
        for index in offsets {
            let dessert = desserts[index]
            viewContext.delete(dessert)
        }
        saveContext()
    }

    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("Erreur de sauvegarde : \(error.localizedDescription)")
        }
    }
}

#Preview {
    DessertListView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
