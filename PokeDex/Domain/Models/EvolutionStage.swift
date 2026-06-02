//
//  EvolutionStage.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// A stage of the evolution chain (flattened into an ordered list).
struct EvolutionStage: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let imageURL: URL?

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", id) }
}
