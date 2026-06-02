//
//  PokemonListViewModel.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// ViewModel for the Pokémon list (MVVM, isolated to the `@MainActor`).
///
/// Talks directly to the `PokemonRepository`. Handles:
/// - Loading the first page and subsequent ones (infinite scroll).
/// - Observable screen state (`PokemonListState`).
/// - Local search by any element (name, number or type).
@MainActor
@Observable
final class PokemonListViewModel {
    private(set) var state: PokemonListState = .idle
    private(set) var pokemons: [Pokemon] = []
    private(set) var isLoadingNextPage = false

    /// Search field text (bound from the view).
    var searchText = ""

    /// Types selected in the chip bar (additional filter, OR'd together).
    var selectedTypes: Set<PokemonType> = []

    /// Effective list to display, already filtered by search + types.
    var filteredPokemons: [Pokemon] {
        Self.filter(pokemons, query: searchText, types: selectedTypes)
    }

    /// Types present in what's already loaded, in `PokemonType`'s canonical order.
    var availableTypes: [PokemonType] {
        let present = Set(pokemons.flatMap(\.types))
        return PokemonType.allCases.filter { $0 != .unknown && present.contains($0) }
    }

    var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Whether any local filter is active (text or types).
    var isFiltering: Bool {
        isSearching || !selectedTypes.isEmpty
    }

    func toggleType(_ type: PokemonType) {
        if selectedTypes.contains(type) {
            selectedTypes.remove(type)
        } else {
            selectedTypes.insert(type)
        }
    }

    /// Ids marked as favorites (in-memory mirror of SwiftData so the row
    /// reacts without querying the store on every render).
    private(set) var favoriteIDs: Set<Int> = []

    private let repository: PokemonRepository
    private let favoritesStore: FavoritesStore
    private let pageSize: Int
    private var nextOffset: Int? = 0

    init(repository: PokemonRepository,
         favoritesStore: FavoritesStore,
         pageSize: Int = 20) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        self.pageSize = pageSize
    }

    // MARK: - Favorites

    /// Re-syncs favorites from the store (call when the screen appears).
    func refreshFavorites() {
        favoriteIDs = Set(favoritesStore.fetchAll().map(\.pokemonID))
    }

    func isFavorite(_ pokemon: Pokemon) -> Bool {
        favoriteIDs.contains(pokemon.id)
    }

    func toggleFavorite(_ pokemon: Pokemon) {
        let nowFavorite = favoritesStore.toggle(id: pokemon.id, name: pokemon.name)
        if nowFavorite {
            favoriteIDs.insert(pokemon.id)
        } else {
            favoriteIDs.remove(pokemon.id)
        }
    }

    /// View entry point; loads the first page only once.
    func onAppear() async {
        guard pokemons.isEmpty, state == .idle else { return }
        await loadFirstPage()
    }

    func loadFirstPage() async {
        state = .loading
        nextOffset = 0
        do {
            let page = try await repository.fetchPokemonList(limit: pageSize, offset: 0)
            pokemons = page.items
            nextOffset = page.nextOffset
            refreshFavorites()
            state = .loaded
        } catch {
            state = .error(Self.message(for: error))
        }
    }

    /// Loads the next page when nearing the end. Does not paginate while a
    /// search is active (the filter is local over what's already loaded).
    func loadNextPageIfNeeded(currentItem: Pokemon) async {
        guard !isFiltering,
              !isLoadingNextPage,
              let offset = nextOffset,
              pokemons.last?.id == currentItem.id else { return }

        await loadNextPage(offset: offset)
    }

    func retry() async {
        await loadFirstPage()
    }

    private func loadNextPage(offset: Int) async {
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }
        do {
            let page = try await repository.fetchPokemonList(limit: pageSize, offset: offset)
            pokemons.append(contentsOf: page.items)
            nextOffset = page.nextOffset
        } catch {
            // Fail silently on pagination so we don't break the already
            // loaded list; the offset is kept to retry when scrolling.
            nextOffset = offset
        }
    }

    // MARK: - Filtering (static and pure → easy to test)

    static func filter(_ pokemons: [Pokemon],
                       query: String,
                       types: Set<PokemonType> = []) -> [Pokemon] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return pokemons.filter { pokemon in
            matchesQuery(pokemon, term: term) && matchesTypes(pokemon, types: types)
        }
    }

    private static func matchesQuery(_ pokemon: Pokemon, term: String) -> Bool {
        guard !term.isEmpty else { return true }
        return pokemon.name.lowercased().contains(term)
            || pokemon.formattedNumber.lowercased().contains(term)
            || String(pokemon.id).contains(term)
            || pokemon.types.contains { $0.rawValue.contains(term) }
    }

    private static func matchesTypes(_ pokemon: Pokemon, types: Set<PokemonType>) -> Bool {
        guard !types.isEmpty else { return true }
        return !Set(pokemon.types).isDisjoint(with: types)
    }

    private static func message(for error: Error) -> String {
        (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
    }
}
