import Foundation

/// Una página del listado paginado de Pokémon.
struct PokemonPage: Equatable, Sendable {
    let items: [Pokemon]
    /// Offset de la siguiente página, o `nil` cuando no hay más resultados.
    let nextOffset: Int?

    var canLoadMore: Bool { nextOffset != nil }
}
