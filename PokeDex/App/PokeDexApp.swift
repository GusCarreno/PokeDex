//
//  PokeDexApp.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI
import SwiftData

@main
struct PokeDexApp: App {
    @State private var coordinator = AppCoordinator()
    private let container = AppContainer.shared

    var body: some Scene {
        WindowGroup {
            RootTabView(coordinator: coordinator, container: container)
                .modelContainer(container.modelContainer)
        }
    }
}
