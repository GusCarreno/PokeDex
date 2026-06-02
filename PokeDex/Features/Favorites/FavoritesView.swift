//
//  FavoritesView.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// List of favorite Pokémon. Allows navigating to the detail and deleting by swiping.
struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel

    init(viewModel: FavoritesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("Favorites")
            .onAppear { viewModel.reload() }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.favorites.isEmpty {
            ContentUnavailableView {
                Label("No favorites", systemImage: "heart")
            } description: {
                Text("Mark a Pokémon with ♥ on its detail screen to see it here.")
            }
        } else {
            List {
                ForEach(viewModel.favorites) { favorite in
                    NavigationLink(value: Route.pokemonDetail(id: favorite.pokemonID, name: favorite.name)) {
                        HStack(spacing: 12) {
                            Text(favorite.formattedNumber)
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                            Text(favorite.displayName)
                                .font(.headline)
                        }
                    }
                }
                .onDelete { viewModel.remove(at: $0) }
            }
            .listStyle(.plain)
        }
    }
}
