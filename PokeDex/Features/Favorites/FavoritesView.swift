import SwiftUI

/// Lista de Pokémon favoritos. Permite navegar al detalle y borrar deslizando.
struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel

    init(viewModel: FavoritesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("Favoritos")
            .onAppear { viewModel.reload() }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.favorites.isEmpty {
            ContentUnavailableView {
                Label("Sin favoritos", systemImage: "heart")
            } description: {
                Text("Marca un Pokémon con ♥ en su detalle para verlo aquí.")
            }
        } else {
            List {
                ForEach(viewModel.favorites) { favorite in
                    NavigationLink(value: Route.pokemonDetail(id: favorite.id, name: favorite.name)) {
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
