import Foundation

/// State of the initial load of the list screen.
enum PokemonListState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}
