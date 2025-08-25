//
//  ContentView.swift
//  Projet-etape-1
//
//  Created by HICHAM BIFDEN on 2025-06-24.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showContent = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Titre de la page
                        Text("Les desserts")
                            .font(.largeTitle).bold()
                            .padding(.horizontal)
                            .padding(.top)
                            .opacity(showContent ? 1 : 0)
                            .animation(.easeIn(duration: 0.6), value: showContent)
                        
                        // Liste des desserts
                        ForEach(dataManager.desserts) { dessert in
                            DessertRow(dessert: dessert)
                                .environmentObject(dataManager)
                                .opacity(showContent ? 1 : 0)
                                .offset(y: showContent ? 0 : 20)
                                .animation(
                                    .easeInOut(duration: 0.8)
                                    .delay(Double(dataManager.desserts.firstIndex(of: dessert) ?? 0) * 0.1),
                                    value: showContent
                                )
                        }
                        
                        Spacer()
                    }
                }
                
                // Vue du panier
                CartView()
                    .environmentObject(dataManager)
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .onAppear {
                dataManager.loadSampleData()
                
                withAnimation {
                    showContent = true
                }
            }
        }
    }
}

// Vue pour afficher une ligne de dessert
struct DessertRow: View {
    let dessert: Dessert
    @EnvironmentObject var dataManager: DataManager
    
    private var isInOrder: Bool {
        dataManager.currentOrder?.desserts?.contains(dessert) ?? false
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottom) {
                // Image du dessert
                if let imageName = dessert.imageName, imageName.hasPrefix("http") {
                    AsyncImage(url: URL(string: imageName)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(height: 140)
                    .clipped()
                    .cornerRadius(16)
                } else if let imageName = dessert.imageName {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 140)
                        .clipped()
                        .cornerRadius(16)
                }
                
                // Bouton "Ajouter au panier"
                if !isInOrder {
                    Button(action: {
                        print("Produit ajouté au panier : \(dessert.name ?? "Nom inconnu")")
                        dataManager.addDessertToOrder(dessert)
                    }) {
                        HStack(spacing: 8) {
                            Image("icon-add-to-cart")
                                .resizable()
                                .frame(width: 16, height: 16)
                            Text("Ajouter au panier")
                                .font(.caption)
                                .bold()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(16)
                        .shadow(radius: 2)
                    }
                    .padding(.bottom, 8)
                }
            }
            
            // Détails du dessert
            Text(dessert.type ?? "")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(dessert.name ?? "")
                .font(.headline)
            Text(String(format: "$%.2f", dessert.price))
                .font(.subheadline)
                .foregroundColor(Color("orangeh"))
                .bold()
        }
        .padding(.horizontal)
    }
}

// Vue du panier
struct CartView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var removingItems: Set<UUID> = []
    
    private var orderItems: [Dessert] {
        guard let order = dataManager.currentOrder,
              let desserts = order.desserts?.allObjects as? [Dessert] else {
            return []
        }
        return desserts
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !orderItems.isEmpty {
                // Titre du panier
                Text("Votre panier (\(orderItems.count))")
                    .font(.headline)
                
                // Liste des items dans le panier
                ForEach(orderItems) { dessert in
                    HStack {
                        Text(dessert.name ?? "")
                        Spacer()
                        
                        // Bouton de suppression
                        Button(action: {
                            removingItems.insert(dessert.id ?? UUID())
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                                dataManager.removeDessertFromOrder(dessert)
                                removingItems.remove(dessert.id ?? UUID())
                            }
                        }) {
                            Image("icon-remove-item")
                                .resizable()
                                .frame(width: 18, height: 18)
                        }
                    }
                    .opacity(removingItems.contains(dessert.id ?? UUID()) ? 0.0 : 1.0)
                    .animation(.easeInOut(duration: 0.9), value: removingItems.contains(dessert.id ?? UUID()))
                }
                
                Divider()
                
                // Total de la commande
                HStack {
                    Text("Total de la commande")
                        .font(.headline)
                    Spacer()
                    Text(String(format: "$%.2f", dataManager.currentOrder?.totalAmount ?? 0.0))
                        .font(.headline)
                }
                
                // Bouton de confirmation
                Button(action: {
                    dataManager.confirmOrder()
                }) {
                    HStack {
                        Image("icon-order-confirmed")
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Confirmer votre commande")
                            .bold()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(24)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 8)
        .padding([.horizontal, .bottom])
    }
}

#Preview {
    ContentView()
        .environmentObject(DataManager(context: PersistenceController.shared.container.viewContext))
}
