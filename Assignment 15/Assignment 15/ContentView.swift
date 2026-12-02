// Antonio Campbell-Rodriguez
// Assignment 15
// 12/1/26

import SwiftUI

struct Place: Identifiable {
    let id = UUID()
    var name: String
    var location: String
    var icon: String
    var isFavorite: Bool = false
}

struct ContentView: View {

    @State private var places = [
        Place(name: "Disneyland", location: "Anaheim, CA", icon: "sparkles"),
        Place(name: "Yosemite National Park", location: "California", icon: "mountain.2"),
        Place(name: "New York City", location: "New York, NY", icon: "building.2"),
        Place(name: "Santa Monica Pier", location: "Santa Monica, CA", icon: "sun.max")
    ]

    @State private var selectedPlace: Place?
    @State private var showingDetails = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(places) { place in

                    HStack(spacing: 15) {

                        Image(systemName: place.icon)
                            .font(.title2)
                            .foregroundColor(.blue)
                            .frame(width: 45, height: 45)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(10)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(place.name)
                                .font(.headline)

                            Text(place.location)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        if place.isFavorite {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                        }
                    }
                    .padding(.vertical, 5)

                    // CONTEXT MENU
                    .contextMenu {

                        Button {
                            selectedPlace = place
                            showingDetails = true
                        } label: {
                            Label("View Details", systemImage: "info.circle")
                        }

                        Button {
                            toggleFavorite(place)
                        } label: {
                            Label(
                                place.isFavorite ? "Remove Favorite" : "Add to Favorites",
                                systemImage: "star"
                            )
                        }

                        Button(role: .destructive) {
                            deletePlace(place)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Favorite Places")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(places.count) Places")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            .alert("Place Details", isPresented: $showingDetails) {
                Button("OK", role: .cancel) { }
            } message: {
                if let place = selectedPlace {
                    Text("\(place.name)\n\(place.location)")
                }
            }
        }
    }

    // MARK: - Toggle Favorite

    func toggleFavorite(_ place: Place) {
        if let index = places.firstIndex(where: { $0.id == place.id }) {
            places[index].isFavorite.toggle()
        }
    }

    // MARK: - Delete Place

    func deletePlace(_ place: Place) {
        places.removeAll { $0.id == place.id }
    }
}

