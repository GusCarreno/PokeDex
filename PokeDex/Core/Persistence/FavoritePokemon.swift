import Foundation
import SwiftData

/// Pokémon marcado como favorito, persistido con SwiftData.
@Model
final class FavoritePokemon {
    /// Id de Pokédex; único para evitar duplicados.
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
