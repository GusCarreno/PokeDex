import Foundation

/// Estado de la carga inicial de la pantalla de listado.
enum PokemonListState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}
