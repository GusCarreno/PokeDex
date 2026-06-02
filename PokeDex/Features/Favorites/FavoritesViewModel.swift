//
//  FavoritesViewModel.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Favorites ViewModel. Reads/deletes from `FavoritesStore` (SwiftData).
@MainActor
@Observable
final class FavoritesViewModel {
    private(set) var favorites: [FavoritePokemon] = []

    private let favoritesStore: FavoritesStore

    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
    }

    func reload() {
        favorites = favoritesStore.fetchAll()
    }

    func remove(at offsets: IndexSet) {
        for index in offsets {
            favoritesStore.remove(favorites[index])
        }
        reload()
    }
}
