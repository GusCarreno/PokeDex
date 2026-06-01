import SwiftUI

/// Vista raíz: TabView con Pokédex y Favoritos. Cada pestaña tiene su propio
/// `NavigationStack` enlazado a un path del `AppCoordinator`, y ambas registran
/// el destino de navegación (`Route`) resolviéndolo con el `AppContainer`.
struct RootTabView: View {
    @Bindable var coordinator: AppCoordinator
    let container: AppContainer

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            pokedexTab
                .tabItem { Label("Pokédex", systemImage: "list.bullet") }
                .tag(AppCoordinator.Tab.list)

            favoritesTab
                .tabItem { Label("Favoritos", systemImage: "heart.fill") }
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
