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
@Model
final class FavoritePokemon {
    /// Pokédex id; unique to avoid duplicates.
    @Attribute(.unique) var id: Int
    var name: String
    var addedAt: Date

    init(id: Int, name: String, addedAt: Date = .now) {
        self.id = id
        self.name = name
        self.addedAt = addedAt
    }

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", id) }
}
