import SwiftUI

/// Etiqueta con el color del tipo de Pokémon.
struct PokemonTypeBadge: View {
    let type: PokemonType

    var body: some View {
        Text(type.displayName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(type.color, in: Capsule())
            .accessibilityLabel("Tipo \(type.displayName)")
    }
}
