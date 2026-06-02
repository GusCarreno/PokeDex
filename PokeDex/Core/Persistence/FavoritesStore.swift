//
//  FavoritesStore.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation
import SwiftData

/// Access to the favorites persisted with SwiftData. Encapsulates the `ModelContext`
/// so that the ViewModels don't depend directly on SwiftData.
///
/// It is isolated to the `@MainActor` because `ModelContext` is not `Sendable` and is
/// used with the main context of the `ModelContainer`.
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

    /// Toggles the favorite and returns the new state (`true` if it ended up marked).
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
