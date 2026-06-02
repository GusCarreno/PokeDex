//
//  FavoritePokemon.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation
import SwiftData

/// Pokémon marked as a favorite, persisted with SwiftData.
///
/// The Pokédex id is stored as `pokemonID` (not `id`) on purpose: naming a
/// SwiftData `@Model` property `id` collides with `Identifiable`/`PersistentModel`
/// and makes `#Predicate { $0.id == ... }` trap at runtime (EXC_BREAKPOINT).
@Model
final class FavoritePokemon {
    /// Pokédex number; unique to avoid duplicates.
    @Attribute(.unique) var pokemonID: Int
    var name: String
    var addedAt: Date

    init(pokemonID: Int, name: String, addedAt: Date = .now) {
        self.pokemonID = pokemonID
        self.name = name
        self.addedAt = addedAt
    }

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", pokemonID) }
}
