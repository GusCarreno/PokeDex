//
//  PokemonType.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Pokémon types supported by the PokéAPI.
///
/// Pure domain model: it knows nothing about JSON or UI. The associated color is defined in
/// `PokemonType+Color` (UI layer) and the mapping from the API in the data mapper.
enum PokemonType: String, CaseIterable, Sendable, Identifiable, Hashable {
    case normal, fire, water, electric, grass, ice, fighting, poison, ground
    case flying, psychic, bug, rock, ghost, dragon, dark, steel, fairy, stellar
    case unknown

    var id: String { rawValue }

    /// Human-readable name for the UI ("Fire", "Water", ...).
    var displayName: String { rawValue.capitalized }

    /// Creates the type from the API name, with a safe fallback.
    init(apiName: String) {
        self = PokemonType(rawValue: apiName.lowercased()) ?? .unknown
    }
}
