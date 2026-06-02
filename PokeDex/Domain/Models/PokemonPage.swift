//
//  PokemonPage.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// A page of the paginated Pokémon list.
struct PokemonPage: Equatable, Sendable {
    let items: [Pokemon]
    /// Offset of the next page, or `nil` when there are no more results.
    let nextOffset: Int?

    var canLoadMore: Bool { nextOffset != nil }
}
