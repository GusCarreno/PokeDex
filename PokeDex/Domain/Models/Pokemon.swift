import Foundation

/// Modelo de dominio para el listado. Sin JSON keys: es el resultado de mapear
/// el DTO de red. `Hashable`/`Sendable` para usarse en navegación y concurrencia.
struct Pokemon: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let types: [PokemonType]
    let imageURL: URL?

    /// Nombre capitalizado para mostrar ("Bulbasaur").
    var displayName: String { name.capitalized }

    /// Número de Pokédex formateado ("#001").
    var formattedNumber: String { String(format: "#%03d", id) }
}
