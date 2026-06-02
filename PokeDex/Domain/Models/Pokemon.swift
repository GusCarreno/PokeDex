//
//  Pokemon.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Domain model for the list. No JSON keys: it's the result of mapping
/// the network DTO. `Hashable`/`Sendable` so it can be used in navigation and concurrency.
struct Pokemon: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let types: [PokemonType]
    let imageURL: URL?

    /// Capitalized name for display ("Bulbasaur").
    var displayName: String { name.capitalized }

    /// Formatted Pokédex number ("#001").
    var formattedNumber: String { String(format: "#%03d", id) }
}
