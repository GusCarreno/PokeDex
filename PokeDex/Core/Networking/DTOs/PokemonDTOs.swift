//
//  PokemonDTOs.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

// MARK: - List: GET /pokemon?limit=&offset=

struct PokemonListResponseDTO: Decodable, Sendable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [PokemonListItemDTO]
}

/// Each list item carries only a name and the URL of its detail.
struct PokemonListItemDTO: Decodable, Sendable {
    let name: String
    let url: String

    /// Extracts the id from the URL ".../pokemon/132/".
    var id: Int? {
        url.split(separator: "/").last(where: { !$0.isEmpty }).flatMap { Int($0) }
    }
}

// MARK: - Detail: GET /pokemon/{id|name}

struct PokemonDetailDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let baseExperience: Int?
    let height: Int
    let weight: Int
    let types: [TypeSlotDTO]
    let abilities: [AbilitySlotDTO]
    let stats: [StatSlotDTO]
    let sprites: SpritesDTO

    enum CodingKeys: String, CodingKey {
        case id, name, height, weight, types, abilities, stats, sprites
        case baseExperience = "base_experience"
    }
}

struct TypeSlotDTO: Decodable, Sendable {
    let slot: Int
    let type: NamedResourceDTO
}

struct AbilitySlotDTO: Decodable, Sendable {
    let ability: NamedResourceDTO
}

struct StatSlotDTO: Decodable, Sendable {
    let baseStat: Int
    let stat: NamedResourceDTO

    enum CodingKeys: String, CodingKey {
        case stat
        case baseStat = "base_stat"
    }
}

struct NamedResourceDTO: Decodable, Sendable {
    let name: String
    let url: String
}

struct SpritesDTO: Decodable, Sendable {
    let frontDefault: String?
    let other: OtherSpritesDTO?

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
        case other
    }
}

struct OtherSpritesDTO: Decodable, Sendable {
    let officialArtwork: OfficialArtworkDTO?

    enum CodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
}

struct OfficialArtworkDTO: Decodable, Sendable {
    let frontDefault: String?

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
    }
}
