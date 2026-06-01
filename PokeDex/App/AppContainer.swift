import Foundation
import SwiftData

/// Composition root / DI manual por singleton. Es el único lugar que conoce las
/// implementaciones concretas; el resto del código depende de protocolos.
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let apiClient: APIClient
    let imageCache: ImageCaching
    let pokemonRepository: PokemonRepository
    let modelContainer: ModelContainer

    init(apiClient: APIClient = DefaultAPIClient(),
         imageCache: ImageCaching = ImageCache.shared) {
        self.apiClient = apiClient
        self.imageCache = imageCache
        self.pokemonRepository = PokemonRepositoryImpl(apiClient: apiClient)
        do {
            self.modelContainer = try ModelContainer(for: FavoritePokemon.self)
        } catch {
            fatalError("No se pudo crear el ModelContainer de SwiftData: \(error)")
        }
    }

    private var modelContext: ModelContext { modelContainer.mainContext }

    // MARK: - Factories de ViewModels

    func makePokemonListViewModel() -> PokemonListViewModel {
        PokemonListViewModel(
            repository: pokemonRepository,
            favoritesStore: FavoritesStore(modelContext: modelContext)
        )
    }

    func makePokemonDetailViewModel(id: Int, name: String) -> PokemonDetailViewModel {
        PokemonDetailViewModel(
            id: id,
            name: name,
            repository: pokemonRepository,
            favoritesStore: FavoritesStore(modelContext: modelContext)
        )
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(favoritesStore: FavoritesStore(modelContext: modelContext))
    }
}
