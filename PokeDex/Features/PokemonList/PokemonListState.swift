//
//  PokemonListState.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// State of the initial load of the list screen.
enum PokemonListState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}
