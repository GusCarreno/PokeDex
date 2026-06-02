//
//  PokemonRepositoryTests.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Testing
import Foundation
@testable import PokeDex

@Suite("PokemonRepository")
struct PokemonRepositoryTests {

    @Test("List: maps items in order, with types and image, and computes nextOffset")
    func fetchList_mapsItems() async throws {
        let client = MockAPIClient(responses: TestJSON.responses(next: true))
        let sut = PokemonRepositoryImpl(apiClient: client)

        let page = try await sut.fetchPokemonList(limit: 2, offset: 0)

        #expect(page.items.count == 2)
        #expect(page.items[0].id == 1)
        #expect(page.items[0].name == "bulbasaur")
        #expect(page.items[0].types == [.grass, .poison])
        #expect(page.items[0].imageURL?.absoluteString == "https://img/official/1.png")
        #expect(page.items[1].id == 2)            // order preserved
        #expect(page.nextOffset == 2)             // there are more pages
    }

    @Test("List: last page leaves nextOffset nil")
    func fetchList_lastPage_hasNilNextOffset() async throws {
        let client = MockAPIClient(responses: TestJSON.responses(next: false))
        let sut = PokemonRepositoryImpl(apiClient: client)

        let page = try await sut.fetchPokemonList(limit: 2, offset: 0)

        #expect(page.nextOffset == nil)
        #expect(page.canLoadMore == false)
    }

    @Test("Detail: maps the full model")
    func fetchDetail_mapsFullModel() async throws {
        let client = MockAPIClient(responses: TestJSON.responses(next: true))
        let sut = PokemonRepositoryImpl(apiClient: client)

        let detail = try await sut.fetchPokemonDetail(id: 1)

        #expect(detail.name == "bulbasaur")
        #expect(detail.types == [.grass, .poison])
        #expect(detail.abilities == ["overgrow", "chlorophyll"])
        #expect(detail.stats.first == PokemonStat(name: "hp", value: 45))
        #expect(detail.heightDecimeters == 7)
        #expect(detail.weightHectograms == 69)
    }

    @Test("Evolution: flattens the chain in order with derived ids")
    func fetchEvolution_flattensChain() async throws {
        let client = MockAPIClient(responses: TestJSON.responses(next: true))
        let sut = PokemonRepositoryImpl(apiClient: client)

        let stages = try await sut.fetchEvolutionChain(forPokemonID: 1)

        #expect(stages.map(\.id) == [1, 2, 3])
        #expect(stages.map(\.name) == ["bulbasaur", "ivysaur", "venusaur"])
        #expect(stages[0].imageURL?.absoluteString.hasSuffix("official-artwork/1.png") == true)
    }

    @Test("List: propagates the APIClient error")
    func fetchList_propagatesError() async {
        let client = MockAPIClient(error: .requestFailed(statusCode: 500))
        let sut = PokemonRepositoryImpl(apiClient: client)

        await #expect(throws: APIError.self) {
            _ = try await sut.fetchPokemonList(limit: 2, offset: 0)
        }
    }
}
