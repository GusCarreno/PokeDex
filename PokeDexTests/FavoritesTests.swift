//
//  FavoritesTests.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Testing
import Foundation
@testable import PokeDex

@MainActor
@Suite("Favorites")
struct FavoritesTests {

    @Test("FavoritesStore: toggle toggles and persists the state")
    func store_toggle() {
        let store = SwiftDataTestSupport.makeStore()

        #expect(store.isFavorite(id: 1) == false)

        let added = store.toggle(id: 1, name: "bulbasaur")
        #expect(added == true)
        #expect(store.isFavorite(id: 1))
        #expect(store.fetchAll().count == 1)

        let removed = store.toggle(id: 1, name: "bulbasaur")
        #expect(removed == false)
        #expect(store.isFavorite(id: 1) == false)
        #expect(store.fetchAll().isEmpty)
    }

    @Test("FavoritesStore: fetchAll sorts by addedAt descending")
    func store_fetchAll_sortedByDateDesc() {
        let context = SwiftDataTestSupport.makeInMemoryContext()
        let store = FavoritesStore(modelContext: context)

        context.insert(FavoritePokemon(pokemonID: 1, name: "bulbasaur",
                                       addedAt: Date(timeIntervalSince1970: 100)))
        context.insert(FavoritePokemon(pokemonID: 4, name: "charmander",
                                       addedAt: Date(timeIntervalSince1970: 200)))
        try? context.save()

        #expect(store.fetchAll().map(\.pokemonID) == [4, 1]) // the most recent first
    }

    @Test("FavoritesViewModel: reload publishes favorites and remove deletes them")
    func viewModel_reloadAndRemove() {
        let store = SwiftDataTestSupport.makeStore()
        store.toggle(id: 1, name: "bulbasaur")
        store.toggle(id: 4, name: "charmander")

        let sut = FavoritesViewModel(favoritesStore: store)
        sut.reload()
        #expect(sut.favorites.count == 2)

        sut.remove(at: IndexSet(integer: 0))
        #expect(sut.favorites.count == 1)
        #expect(store.fetchAll().count == 1)
    }
}
