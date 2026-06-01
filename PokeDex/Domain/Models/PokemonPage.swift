import Foundation

/// A page of the paginated Pokémon list.
struct PokemonPage: Equatable, Sendable {
    let items: [Pokemon]
    /// Offset of the next page, or `nil` when there are no more results.
    let nextOffset: Int?

    var canLoadMore: Bool { nextOffset != nil }
}
