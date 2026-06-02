//
//  PokemonRepositoryImpl.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Implementation of `PokemonRepository` against the PokéAPI.
///
/// The list (`/pokemon`) only brings name + URL, so for each item
/// its detail (`/pokemon/{id}`) is requested **in parallel** with a `TaskGroup`,
/// preserving the order, to obtain types and image.
final class PokemonRepositoryImpl: PokemonRepository {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage {
        let response: PokemonListResponseDTO = try await apiClient.request(
            .pokemonList(limit: limit, offset: offset)
        )

        let ids = response.results.compactMap(\.id)
        let items = try await fetchDetails(ids: ids)

        let nextOffset = response.next != nil ? offset + limit : nil
        return PokemonPage(items: items, nextOffset: nextOffset)
    }

    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        let dto: PokemonDetailDTO = try await apiClient.request(.pokemonDetail(id: id))
        return PokemonMapper.mapToDetail(dto)
    }

    func fetchEvolutionChain(forPokemonID id: Int) async throws -> [EvolutionStage] {
        let species: PokemonSpeciesDTO = try await apiClient.request(.pokemonSpecies(id: id))
        guard let chainID = EvolutionMapper.chainID(from: species) else {
            throw APIError.decoding("Invalid evolution chain URL.")
        }
        let chain: EvolutionChainDTO = try await apiClient.request(.evolutionChain(id: chainID))
        return EvolutionMapper.flatten(chain)
    }

    /// Downloads the details in parallel and returns them in the same order as the ids.
    private func fetchDetails(ids: [Int]) async throws -> [Pokemon] {
        let apiClient = self.apiClient

        return try await withThrowingTaskGroup(of: (Int, Pokemon).self) { group in
            for (index, id) in ids.enumerated() {
                group.addTask {
                    let dto: PokemonDetailDTO = try await apiClient.request(.pokemonDetail(id: id))
                    return (index, PokemonMapper.mapToPokemon(dto))
                }
            }

            var ordered = [Pokemon?](repeating: nil, count: ids.count)
            for try await (index, pokemon) in group {
                ordered[index] = pokemon
            }
            return ordered.compactMap { $0 }
        }
    }
}
