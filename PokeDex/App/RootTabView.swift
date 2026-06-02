//
//  RootTabView.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Root view: a TabView with Pokédex and Favorites. Each tab has its own
/// `NavigationStack` bound to a path on the `AppCoordinator`, and both register
/// the navigation destination (`Route`), resolving it via the `AppContainer`.
struct RootTabView: View {
    @Bindable var coordinator: AppCoordinator
    let container: AppContainer

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            pokedexTab
                .tabItem { Label("Pokédex", systemImage: "list.bullet") }
                .tag(AppCoordinator.Tab.list)

            favoritesTab
                .tabItem { Label("Favorites", systemImage: "heart.fill") }
                .tag(AppCoordinator.Tab.favorites)
        }
        .environment(\.imageCache, container.imageCache)
    }

    private var pokedexTab: some View {
        NavigationStack(path: $coordinator.listPath) {
            PokemonListView(viewModel: container.makePokemonListViewModel())
                .navigationDestination(for: Route.self, destination: destination)
        }
    }

    private var favoritesTab: some View {
        NavigationStack(path: $coordinator.favoritesPath) {
            FavoritesView(viewModel: container.makeFavoritesViewModel())
                .navigationDestination(for: Route.self, destination: destination)
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case let .pokemonDetail(id, name):
            PokemonDetailView(viewModel: container.makePokemonDetailViewModel(id: id, name: name))
        }
    }
}
