import SwiftUI

/// Badge with the Pokémon type's color.
struct PokemonTypeBadge: View {
    let type: PokemonType

    var body: some View {
        Text(type.displayName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(type.color, in: Capsule())
            .accessibilityLabel("Type \(type.displayName)")
    }
}
