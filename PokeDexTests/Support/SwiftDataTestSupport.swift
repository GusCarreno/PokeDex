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
    /// Keeps every created container alive for the lifetime of the test process.
    ///
    /// `ModelContext` holds a non-owning reference to its `ModelContainer`, so a
    /// container that nobody retains gets deallocated as soon as the factory
    /// returns — and the next fetch on its (now dangling) context traps with
    /// EXC_BREAKPOINT. Retaining the containers here makes the tests deterministic.
    private static var retainedContainers: [ModelContainer] = []

    static func makeInMemoryContext() -> ModelContext {
        let container = try! ModelContainer(
            for: FavoritePokemon.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        retainedContainers.append(container)
        return container.mainContext
    }

    static func makeStore() -> FavoritesStore {
        FavoritesStore(modelContext: makeInMemoryContext())
    }
}
