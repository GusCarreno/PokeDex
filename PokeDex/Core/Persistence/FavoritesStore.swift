import Foundation
import SwiftData

/// Acceso a los favoritos persistidos con SwiftData. Encapsula el `ModelContext`
/// para que los ViewModels no dependan directamente de SwiftData.
///
/// Está aislado al `@MainActor` porque `ModelContext` no es `Sendable` y se usa
/// con el contexto principal del `ModelContainer`.
@MainActor
final class FavoritesStore {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() -> [FavoritePokemon] {
        let descriptor = FetchDescriptor<FavoritePokemon>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func isFavorite(id: Int) -> Bool {
        let descriptor = FetchDescriptor<FavoritePokemon>(
            predicate: #Predicate { $0.id == id }
        )
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0
        return count > 0
    }

    /// Alterna el favorito y devuelve el nuevo estado (`true` si quedó marcado).
    @discardableResult
    func toggle(id: Int, name: String) -> Bool {
        if let existing = favorite(id: id) {
            modelContext.delete(existing)
            try? modelContext.save()
            return false
        } else {
            modelContext.insert(FavoritePokemon(id: id, name: name))
            try? modelContext.save()
            return true
        }
    }

    func remove(_ favorite: FavoritePokemon) {
        modelContext.delete(favorite)
        try? modelContext.save()
    }

    private func favorite(id: Int) -> FavoritePokemon? {
        let descriptor = FetchDescriptor<FavoritePokemon>(
            predicate: #Predicate { $0.id == id }
        )
        return try? modelContext.fetch(descriptor).first
    }
}
