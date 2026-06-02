//
//  TypeFilterBar.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Horizontal chip bar to filter the list by type.
struct TypeFilterBar: View {
    let types: [PokemonType]
    let selected: Set<PokemonType>
    let onToggle: (PokemonType) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(types) { type in
                    TypeFilterChip(
                        type: type,
                        isSelected: selected.contains(type),
                        action: { onToggle(type) }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}

private struct TypeFilterChip: View {
    let type: PokemonType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(type.displayName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? .white : type.color)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(isSelected ? type.color : type.color.opacity(0.15))
                )
                .overlay(
                    Capsule().strokeBorder(type.color.opacity(isSelected ? 0 : 0.4))
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Filter by type \(type.displayName)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
