import Foundation
import SwiftData
@testable import PokeDex

/// Utilidades para tests que usan SwiftData con un contenedor en memoria
/// (aislado por test, sin tocar disco).
@MainActor
enum SwiftDataTestSupport {
    static func makeInMemoryContext() -> ModelContext {
        let container = try! ModelContainer(
            for: FavoritePokemon.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return container.mainContext
    }

    static func makeStore() -> FavoritesStore {
        FavoritesStore(modelContext: makeInMemoryContext())
    }
}
