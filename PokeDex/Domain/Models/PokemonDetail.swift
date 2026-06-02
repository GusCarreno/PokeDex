//
//  PokemonDetail.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Domain model for the detail screen (richer than `Pokemon`).
struct PokemonDetail: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let types: [PokemonType]
    let imageURL: URL?
    /// Height in decimeters (as the API returns it).
    let heightDecimeters: Int
    /// Weight in hectograms (as the API returns it).
    let weightHectograms: Int
    let baseExperience: Int?
    let abilities: [String]
    let stats: [PokemonStat]

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", id) }

    /// Height in meters ("0.7 m").
    var formattedHeight: String {
        String(format: "%.1f m", Double(heightDecimeters) / 10.0)
    }

    /// Weight in kilograms ("6.9 kg").
    var formattedWeight: String {
        String(format: "%.1f kg", Double(weightHectograms) / 10.0)
    }
}

struct PokemonStat: Equatable, Hashable, Sendable, Identifiable {
    let name: String
    let value: Int

    var id: String { name }
    var displayName: String {
        name.replacingOccurrences(of: "-", with: " ").capitalized
    }
}
