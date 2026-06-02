//
//  AppCoordinator.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Navigation destinations. Being `Hashable`, they're pushed onto the `NavigationPath`.
/// It carries only `id` and `name`: the full detail is loaded by its ViewModel.
enum Route: Hashable {
    case pokemonDetail(id: Int, name: String)
}

/// Lightweight coordinator: centralizes navigation state (the selected tab and one
/// `NavigationPath` per tab). Views use `NavigationLink(value:)`, so the coordinator
/// only owns the state; there are no nested coordinators.
@MainActor
@Observable
final class AppCoordinator {
    enum Tab: Hashable {
        case list
        case favorites
    }

    var selectedTab: Tab = .list
    var listPath = NavigationPath()
    var favoritesPath = NavigationPath()

    func openDetail(id: Int, name: String) {
        listPath.append(Route.pokemonDetail(id: id, name: name))
    }

    func popToRoot() {
        listPath = NavigationPath()
        favoritesPath = NavigationPath()
    }
}
