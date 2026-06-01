import Foundation

/// Modelo de dominio para la pantalla de detalle (más rico que `Pokemon`).
struct PokemonDetail: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let types: [PokemonType]
    let imageURL: URL?
    /// Altura en decímetros (como entrega la API).
    let heightDecimeters: Int
    /// Peso en hectogramos (como entrega la API).
    let weightHectograms: Int
    let baseExperience: Int?
    let abilities: [String]
    let stats: [PokemonStat]

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", id) }

    /// Altura en metros ("0.7 m").
    var formattedHeight: String {
        String(format: "%.1f m", Double(heightDecimeters) / 10.0)
    }

    /// Peso en kilogramos ("6.9 kg").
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
