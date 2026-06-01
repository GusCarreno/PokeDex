import SwiftUI

/// Fila del listado: thumbnail con caché, nombre, número y tipos.
struct PokemonRowView: View {
    let pokemon: Pokemon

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
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
