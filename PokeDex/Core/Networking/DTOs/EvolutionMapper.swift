//
//  EvolutionMapper.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Flattens the evolution chain (a recursive structure) into an ordered list of
/// stages. For branching chains (e.g. Eevee) it traverses depth-first.
enum EvolutionMapper {
    /// Evolution chain id derived from the `/pokemon-species` URL.
    static func chainID(from species: PokemonSpeciesDTO) -> Int? {
        resourceID(from: species.evolutionChain.url)
    }

    static func flatten(_ dto: EvolutionChainDTO) -> [EvolutionStage] {
        var stages: [EvolutionStage] = []

        func walk(_ link: ChainLinkDTO) {
            if let id = resourceID(from: link.species.url) {
                stages.append(
                    EvolutionStage(
                        id: id,
                        name: link.species.name,
                        imageURL: officialArtworkURL(id: id)
                    )
                )
            }
            link.evolvesTo.forEach(walk)
        }

        walk(dto.chain)
        return stages
    }

    /// Official artwork derived from the id (avoids an extra request per stage).
    static func officialArtworkURL(id: Int) -> URL? {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")
    }

    /// Extracts the trailing id from a PokéAPI resource URL (".../{id}/").
    static func resourceID(from url: String) -> Int? {
        url.split(separator: "/").last(where: { !$0.isEmpty }).flatMap { Int($0) }
    }
}
