import Foundation

/// Tipos de Pokémon soportados por la PokéAPI.
///
/// Modelo de dominio puro: no conoce JSON ni UI. El color asociado se define en
/// `PokemonType+Color` (capa de UI) y el mapeo desde la API en el mapper de datos.
enum PokemonType: String, CaseIterable, Sendable, Identifiable, Hashable {
    case normal, fire, water, electric, grass, ice, fighting, poison, ground
    case flying, psychic, bug, rock, ghost, dragon, dark, steel, fairy, stellar
    case unknown

    var id: String { rawValue }

    /// Nombre legible para la UI ("Fire", "Water", ...).
    var displayName: String { rawValue.capitalized }

    /// Crea el tipo a partir del nombre de la API, con fallback seguro.
    init(apiName: String) {
        self = PokemonType(rawValue: apiName.lowercased()) ?? .unknown
    }
}
