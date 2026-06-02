//
//  EvolutionDTOs.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

// MARK: - GET /pokemon-species/{id}

struct PokemonSpeciesDTO: Decodable, Sendable {
    let evolutionChain: EvolutionChainRefDTO

    enum CodingKeys: String, CodingKey {
        case evolutionChain = "evolution_chain"
    }
}

struct EvolutionChainRefDTO: Decodable, Sendable {
    let url: String
}

// MARK: - GET /evolution-chain/{id}

struct EvolutionChainDTO: Decodable, Sendable {
    let chain: ChainLinkDTO
}

/// Recursive node of the evolution chain.
struct ChainLinkDTO: Decodable, Sendable {
    let species: NamedResourceDTO
    let evolvesTo: [ChainLinkDTO]

    enum CodingKeys: String, CodingKey {
        case species
        case evolvesTo = "evolves_to"
    }
}
