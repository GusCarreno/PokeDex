import Foundation

/// ViewModel del detalle. Carga el `PokemonDetail` completo por id y gestiona el
/// estado de favorito (persistido vía `FavoritesStore`/SwiftData).
@MainActor
@Observable
final class PokemonDetailViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(PokemonDetail)
        case error(String)
    }

    let id: Int
    let name: String

    private(set) var state: State = .idle
    private(set) var isFavorite = false
    /// Cadena evolutiva; carga aparte y no bloquea la pantalla si falla.
    private(set) var evolution: [EvolutionStage] = []

    private let repository: PokemonRepository
    private let favoritesStore: FavoritesStore

    init(id: Int,
         name: String,
         repository: PokemonRepository,
         favoritesStore: FavoritesStore) {
        self.id = id
        self.name = name
        self.repository = repository
        self.favoritesStore = favoritesStore
    }

    var displayName: String { name.capitalized }

    func onAppear() async {
        isFavorite = favoritesStore.isFavorite(id: id)
        guard case .idle = state else { return }
        await load()
    }

    func load() async {
        state = .loading
        do {
            let detail = try await repository.fetchPokemonDetail(id: id)
            state = .loaded(detail)
            await loadEvolution()
        } catch {
            state = .error((error as? LocalizedError)?.errorDescription ?? error.localizedDescription)
        }
    }

    /// La evolución es complementaria: si falla, la pantalla sigue siendo válida.
    private func loadEvolution() async {
        evolution = (try? await repository.fetchEvolutionChain(forPokemonID: id)) ?? []
    }

    func toggleFavorite() {
        isFavorite = favoritesStore.toggle(id: id, name: name)
    }
}
