//
//  PokemonDetailViewModel.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Detail ViewModel. Loads the full `PokemonDetail` by id and manages the
/// favorite state (persisted via `FavoritesStore`/SwiftData).
@MainActor
@Observable
final class PokemonDetailViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(PokemonDetail)
        case error(String)
    }

    let id: Int
    let name: String

    private(set) var state: State = .idle
    private(set) var isFavorite = false
    /// Evolution chain; loaded separately and does not block the screen if it fails.
    private(set) var evolution: [EvolutionStage] = []

    private let repository: PokemonRepository
    private let favoritesStore: FavoritesStore

    init(id: Int,
         name: String,
         repository: PokemonRepository,
         favoritesStore: FavoritesStore) {
        self.id = id
        self.name = name
        self.repository = repository
        self.favoritesStore = favoritesStore
    }

    var displayName: String { name.capitalized }

    func onAppear() async {
        isFavorite = favoritesStore.isFavorite(id: id)
        guard case .idle = state else { return }
        await load()
    }

    func load() async {
        state = .loading
        do {
            let detail = try await repository.fetchPokemonDetail(id: id)
            state = .loaded(detail)
            await loadEvolution()
        } catch {
            state = .error((error as? LocalizedError)?.errorDescription ?? error.localizedDescription)
        }
    }

    /// Evolution is supplementary: if it fails, the screen remains valid.
    private func loadEvolution() async {
        evolution = (try? await repository.fetchEvolutionChain(forPokemonID: id)) ?? []
    }

    func toggleFavorite() {
        isFavorite = favoritesStore.toggle(id: id, name: name)
    }
}
