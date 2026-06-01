import Foundation

/// Una etapa de la cadena evolutiva (aplanada a una lista ordenada).
struct EvolutionStage: Identifiable, Equatable, Hashable, Sendable {
    let id: Int
    let name: String
    let imageURL: URL?

    var displayName: String { name.capitalized }
    var formattedNumber: String { String(format: "#%03d", id) }
}
