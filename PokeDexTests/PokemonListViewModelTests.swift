//
//  PokemonListViewModelTests.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Testing
import Foundation
@testable import PokeDex

@MainActor
@Suite("PokemonListViewModel")
struct PokemonListViewModelTests {

    private func pokemon(_ id: Int, _ name: String, _ types: [PokemonType]) -> Pokemon {
        Pokemon(id: id, name: name, types: types, imageURL: nil)
    }

    private func makeSUT(_ result: Result<PokemonPage, APIError>) -> PokemonListViewModel {
        PokemonListViewModel(
            repository: MockPokemonRepository(listResult: result),
            favoritesStore: SwiftDataTestSupport.makeStore()
        )
    }

    @Test("loadFirstPage: idle → loaded and publishes the pokémon")
    func loadFirstPage_loaded() async {
        let page = PokemonPage(items: [pokemon(1, "bulbasaur", [.grass])], nextOffset: 2)
        let sut = makeSUT(.success(page))

        #expect(sut.state == .idle)

        await sut.loadFirstPage()

        #expect(sut.state == .loaded)
        #expect(sut.pokemons.count == 1)
        #expect(sut.pokemons.first?.name == "bulbasaur")
    }

    @Test("loadFirstPage: idle → error when the repository fails")
    func loadFirstPage_error() async {
        let sut = makeSUT(.failure(.requestFailed(statusCode: 500)))

        await sut.loadFirstPage()

        if case .error = sut.state {
            // ok
        } else {
            Issue.record("Expected .error state, was \(sut.state)")
        }
        #expect(sut.pokemons.isEmpty)
    }

    @Test("Search: filters by name, type and number")
    func search_filtersByAnyElement() {
        let list = [
            pokemon(1, "bulbasaur", [.grass, .poison]),
            pokemon(4, "charmander", [.fire])
        ]

        #expect(PokemonListViewModel.filter(list, query: "char").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "poison").map(\.id) == [1])
        #expect(PokemonListViewModel.filter(list, query: "fire").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "#004").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "").count == 2)
    }

    @Test("Filter by type: OR between types, and combines with the text")
    func filter_byType_andCombinesWithQuery() {
        let list = [
            pokemon(1, "bulbasaur", [.grass, .poison]),
            pokemon(4, "charmander", [.fire]),
            pokemon(7, "squirtle", [.water])
        ]

        #expect(PokemonListViewModel.filter(list, query: "", types: [.fire]).map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "", types: [.fire, .water]).map(\.id) == [4, 7])
        #expect(PokemonListViewModel.filter(list, query: "saur", types: [.grass]).map(\.id) == [1])
        #expect(PokemonListViewModel.filter(list, query: "char", types: [.water]).isEmpty)
    }

    @Test("availableTypes and toggleType reflect what is loaded")
    func availableTypes_andToggle() async {
        let page = PokemonPage(
            items: [pokemon(1, "bulbasaur", [.grass, .poison]), pokemon(4, "charmander", [.fire])],
            nextOffset: nil
        )
        let sut = makeSUT(.success(page))
        await sut.loadFirstPage()

        #expect(sut.availableTypes == [.fire, .grass, .poison]) // canonical order of PokemonType
        sut.toggleType(.fire)
        #expect(sut.selectedTypes == [.fire])
        #expect(sut.isFiltering)
        sut.toggleType(.fire)
        #expect(sut.selectedTypes.isEmpty)
    }

    @Test("toggleFavorite: reflects the state in favoriteIDs / isFavorite")
    func toggleFavorite_updatesState() async {
        let bulba = pokemon(1, "bulbasaur", [.grass])
        let sut = makeSUT(.success(PokemonPage(items: [bulba], nextOffset: nil)))
        await sut.loadFirstPage()

        #expect(sut.isFavorite(bulba) == false)

        sut.toggleFavorite(bulba)
        #expect(sut.isFavorite(bulba))
        #expect(sut.favoriteIDs == [1])

        sut.toggleFavorite(bulba)
        #expect(sut.isFavorite(bulba) == false)
        #expect(sut.favoriteIDs.isEmpty)
    }
}
