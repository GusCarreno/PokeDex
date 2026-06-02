//
//  PokemonRowView.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// List row: cached thumbnail, name, number, types and favorite.
struct PokemonRowView: View {
    let pokemon: Pokemon
    var isFavorite: Bool = false
    var onToggleFavorite: () -> Void = {}

    var body: some View {
        HStack(spacing: 16) {
            CachedAsyncImage(url: pokemon.imageURL)
                .frame(width: 64, height: 64)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(pokemon.displayName)
                        .font(.headline)
                    Text(pokemon.formattedNumber)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 6) {
                    ForEach(pokemon.types) { type in
                        PokemonTypeBadge(type: type)
                    }
                }
            }

            Spacer(minLength: 0)

            // `.borderless` prevents the tap from triggering the row's NavigationLink.
            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundStyle(isFavorite ? .red : .secondary)
                    .imageScale(.large)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(isFavorite ? "Remove \(pokemon.displayName) from favorites"
                                           : "Add \(pokemon.displayName) to favorites")
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
