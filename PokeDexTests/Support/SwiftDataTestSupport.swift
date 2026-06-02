//
//  SwiftDataTestSupport.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation
import SwiftData
@testable import PokeDex

/// Utilities for tests that use SwiftData with an in-memory container
/// (isolated per test, without touching disk).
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
