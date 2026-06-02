//
//  PokemonMapper.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Translates network DTOs into domain models (no JSON keys leaking upward).
enum PokemonMapper {
    /// Detail → list model (`Pokemon`).
    static func mapToPokemon(_ dto: PokemonDetailDTO) -> Pokemon {
        Pokemon(
            id: dto.id,
            name: dto.name,
            types: mapTypes(dto.types),
            imageURL: imageURL(from: dto.sprites)
        )
    }

    /// Detail → detail model (`PokemonDetail`).
    static func mapToDetail(_ dto: PokemonDetailDTO) -> PokemonDetail {
        PokemonDetail(
            id: dto.id,
            name: dto.name,
            types: mapTypes(dto.types),
            imageURL: imageURL(from: dto.sprites),
            heightDecimeters: dto.height,
            weightHectograms: dto.weight,
            baseExperience: dto.baseExperience,
            abilities: dto.abilities.map { $0.ability.name },
            stats: dto.stats.map { PokemonStat(name: $0.stat.name, value: $0.baseStat) }
        )
    }

    // MARK: - Helpers

    private static func mapTypes(_ slots: [TypeSlotDTO]) -> [PokemonType] {
        slots.sorted { $0.slot < $1.slot }
            .map { PokemonType(apiName: $0.type.name) }
    }

    /// Prefers the "official artwork" (higher quality) and falls back to the default sprite.
    private static func imageURL(from sprites: SpritesDTO) -> URL? {
        let string = sprites.other?.officialArtwork?.frontDefault ?? sprites.frontDefault
        return string.flatMap(URL.init(string:))
    }
}
