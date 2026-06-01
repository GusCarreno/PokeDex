import SwiftUI

/// Pantalla principal: listado de Pokémon con scroll infinito y buscador.
/// La navegación al detalle usa `NavigationLink(value:)`, que apila la ruta en el
/// `NavigationStack` gestionado por el `AppCoordinator`.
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
                prompt: "Buscar por nombre, tipo o número"
            )
            .task { await viewModel.onAppear() }
            .onAppear { viewModel.refreshFavorites() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Cargando Pokémon…")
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
                viewModel.isFiltering ? "Sin resultados" : "Sin Pokémon",
                systemImage: "magnifyingglass"
            )
        } description: {
            Text(viewModel.isFiltering
                 ? "No encontramos Pokémon que coincidan con el filtro."
                 : "No hay Pokémon para mostrar.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Algo salió mal", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Reintentar") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
