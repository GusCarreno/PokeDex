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

/// Nodo recursivo de la cadena evolutiva.
struct ChainLinkDTO: Decodable, Sendable {
    let species: NamedResourceDTO
    let evolvesTo: [ChainLinkDTO]

    enum CodingKeys: String, CodingKey {
        case species
        case evolvesTo = "evolves_to"
    }
}
