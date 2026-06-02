//
//  PokemonRepository.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Contract for the Pokémon repository. Defined by the domain and implemented by
/// the data layer, which receives the `APIClient` (dependency inversion).
protocol PokemonRepository: Sendable {
    /// A page of the list, already enriched with types and image.
    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage

    /// Full detail of a Pokémon by its id.
    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail

    /// The (flattened) evolution chain the Pokémon belongs to.
    func fetchEvolutionChain(forPokemonID id: Int) async throws -> [EvolutionStage]
}
