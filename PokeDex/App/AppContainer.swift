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
        self.modelContainer = AppContainer.makeModelContainer()
    }

    private var modelContext: ModelContext { modelContainer.mainContext }

    /// Builds the SwiftData container resiliently.
    ///
    /// If the on-disk store can't be opened — typically because the model schema
    /// changed without a migration, or the store is corrupted — we rebuild it
    /// (favorites are non-critical local data). As a last resort we fall back to
    /// an in-memory store so the app keeps running instead of crashing.
    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([FavoritePokemon.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            removeStore(at: configuration.url)
            if let rebuilt = try? ModelContainer(for: schema, configurations: configuration) {
                return rebuilt
            }
            let inMemory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            guard let fallback = try? ModelContainer(for: schema, configurations: inMemory) else {
                fatalError("Couldn’t create the SwiftData ModelContainer: \(error)")
            }
            return fallback
        }
    }

    /// Deletes the SQLite store and its `-wal` / `-shm` sidecar files.
    private static func removeStore(at url: URL) {
        let fileManager = FileManager.default
        let directory = url.deletingLastPathComponent()
        let name = url.lastPathComponent
        for suffix in ["", "-wal", "-shm"] {
            try? fileManager.removeItem(at: directory.appendingPathComponent(name + suffix))
        }
    }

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
