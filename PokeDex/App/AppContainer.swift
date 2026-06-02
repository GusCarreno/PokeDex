//
//  AppContainer.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation
import SwiftData

/// Composition root / manual DI via singleton. It's the only place that knows the
/// concrete implementations; the rest of the code depends on protocols.
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let apiClient: APIClient
    let imageCache: ImageCaching
    let pokemonRepository: PokemonRepository
    let modelContainer: ModelContainer

    init(apiClient: APIClient = DefaultAPIClient(),
         imageCache: ImageCaching = ImageCache.shared) {
        self.apiClient = apiClient
        self.imageCache = imageCache
        self.pokemonRepository = PokemonRepositoryImpl(apiClient: apiClient)
        do {
            self.modelContainer = try ModelContainer(for: FavoritePokemon.self)
        } catch {
            fatalError("Couldn’t create the SwiftData ModelContainer: \(error)")
        }
    }

    private var modelContext: ModelContext { modelContainer.mainContext }

    // MARK: - ViewModel Factories

    func makePokemonListViewModel() -> PokemonListViewModel {
        PokemonListViewModel(
            repository: pokemonRepository,
            favoritesStore: FavoritesStore(modelContext: modelContext)
        )
    }

    func makePokemonDetailViewModel(id: Int, name: String) -> PokemonDetailViewModel {
        PokemonDetailViewModel(
            id: id,
            name: name,
            repository: pokemonRepository,
            favoritesStore: FavoritesStore(modelContext: modelContext)
        )
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(favoritesStore: FavoritesStore(modelContext: modelContext))
    }
}
