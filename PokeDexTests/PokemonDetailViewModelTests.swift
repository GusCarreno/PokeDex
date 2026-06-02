//
//  PokemonDetailViewModelTests.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Testing
import Foundation
@testable import PokeDex

@MainActor
@Suite("PokemonDetailViewModel")
struct PokemonDetailViewModelTests {

    private func sampleDetail(id: Int = 1) -> PokemonDetail {
        PokemonDetail(
            id: id, name: "bulbasaur", types: [.grass, .poison], imageURL: nil,
            heightDecimeters: 7, weightHectograms: 69, baseExperience: 64,
            abilities: ["overgrow"], stats: [PokemonStat(name: "hp", value: 45)]
        )
    }

    private func makeSUT(detail: Result<PokemonDetail, APIError>,
                         evolution: Result<[EvolutionStage], APIError> = .success([]),
                         store: FavoritesStore? = nil) -> PokemonDetailViewModel {
        let repo = MockPokemonRepository(
            listResult: .success(PokemonPage(items: [], nextOffset: nil)),
            detailResult: detail,
            evolutionResult: evolution
        )
        return PokemonDetailViewModel(
            id: 1, name: "bulbasaur",
            repository: repo,
            favoritesStore: store ?? SwiftDataTestSupport.makeStore()
        )
    }

    @Test("onAppear: loads detail + evolution → .loaded")
    func load_loaded() async {
        let stages = [
            EvolutionStage(id: 1, name: "bulbasaur", imageURL: nil),
            EvolutionStage(id: 2, name: "ivysaur", imageURL: nil)
        ]
        let sut = makeSUT(detail: .success(sampleDetail()), evolution: .success(stages))

        await sut.onAppear()

        #expect(sut.state == .loaded(sampleDetail()))
        #expect(sut.evolution.map(\.id) == [1, 2])
    }

    @Test("load: detail error → .error")
    func load_error() async {
        let sut = makeSUT(detail: .failure(.requestFailed(statusCode: 404)))

        await sut.load()

        if case .error = sut.state {
            // ok
        } else {
            Issue.record("Expected .error, was \(sut.state)")
        }
    }

    @Test("A failing evolution does not break the screen")
    func evolutionFailure_keepsLoaded() async {
        let sut = makeSUT(detail: .success(sampleDetail()),
                          evolution: .failure(.transport("offline")))

        await sut.load()

        #expect(sut.state == .loaded(sampleDetail()))
        #expect(sut.evolution.isEmpty)
    }

    @Test("toggleFavorite toggles the state and persists")
    func toggleFavorite() async {
        let store = SwiftDataTestSupport.makeStore()
        let sut = makeSUT(detail: .success(sampleDetail()), store: store)

        #expect(sut.isFavorite == false)
        sut.toggleFavorite()
        #expect(sut.isFavorite)
        #expect(store.isFavorite(id: 1))

        sut.toggleFavorite()
        #expect(sut.isFavorite == false)
        #expect(store.isFavorite(id: 1) == false)
    }
}
