//
//  PokemonListView.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Main screen: Pokémon list with infinite scroll and a search field.
/// Navigation to the detail uses `NavigationLink(value:)`, which pushes the route onto the
/// `NavigationStack` managed by the `AppCoordinator`.
struct PokemonListView: View {
    @State private var viewModel: PokemonListViewModel

    init(viewModel: PokemonListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        content
            .navigationTitle("Pokédex")
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search by name, type or number"
            )
            .task { await viewModel.onAppear() }
            .onAppear { viewModel.refreshFavorites() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading Pokémon…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .error(let message):
            errorView(message)

        case .loaded:
            listView
        }
    }

    @ViewBuilder
    private var listView: some View {
        let pokemons = viewModel.filteredPokemons

        VStack(spacing: 0) {
            if !viewModel.availableTypes.isEmpty {
                TypeFilterBar(
                    types: viewModel.availableTypes,
                    selected: viewModel.selectedTypes,
                    onToggle: viewModel.toggleType
                )
            }

            if pokemons.isEmpty {
                emptyView
            } else {
                loadedList(pokemons)
            }
        }
    }

    private func loadedList(_ pokemons: [Pokemon]) -> some View {
        List {
            ForEach(pokemons) { pokemon in
                NavigationLink(value: Route.pokemonDetail(id: pokemon.id, name: pokemon.name)) {
                    PokemonRowView(
                        pokemon: pokemon,
                        isFavorite: viewModel.isFavorite(pokemon),
                        onToggleFavorite: { viewModel.toggleFavorite(pokemon) }
                    )
                }
                .task { await viewModel.loadNextPageIfNeeded(currentItem: pokemon) }
            }

            if viewModel.isLoadingNextPage {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
    }

    private var emptyView: some View {
        ContentUnavailableView {
            Label(
                viewModel.isFiltering ? "No results" : "No Pokémon",
                systemImage: "magnifyingglass"
            )
        } description: {
            Text(viewModel.isFiltering
                 ? "No Pokémon match the filter."
                 : "No Pokémon to show.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
