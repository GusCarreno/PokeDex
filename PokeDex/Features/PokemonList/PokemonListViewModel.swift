import Foundation

/// ViewModel del listado de Pokémon (MVVM, aislado al `@MainActor`).
///
/// Habla directamente con el `PokemonRepository`. Maneja:
/// - Carga de la primera página y siguientes (scroll infinito).
/// - Estado observable de la pantalla (`PokemonListState`).
/// - Búsqueda local por cualquier elemento (nombre, número o tipo).
@MainActor
@Observable
final class PokemonListViewModel {
    private(set) var state: PokemonListState = .idle
    private(set) var pokemons: [Pokemon] = []
    private(set) var isLoadingNextPage = false

    /// Texto del buscador (enlazado desde la vista).
    var searchText = ""

    /// Tipos seleccionados en la barra de chips (filtro adicional, en OR entre sí).
    var selectedTypes: Set<PokemonType> = []

    /// Lista efectiva a mostrar, ya filtrada por buscador + tipos.
    var filteredPokemons: [Pokemon] {
        Self.filter(pokemons, query: searchText, types: selectedTypes)
    }

    /// Tipos presentes en lo ya cargado, en el orden canónico de `PokemonType`.
    var availableTypes: [PokemonType] {
        let present = Set(pokemons.flatMap(\.types))
        return PokemonType.allCases.filter { $0 != .unknown && present.contains($0) }
    }

    var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Hay algún filtro local activo (texto o tipos).
    var isFiltering: Bool {
        isSearching || !selectedTypes.isEmpty
    }

    func toggleType(_ type: PokemonType) {
        if selectedTypes.contains(type) {
            selectedTypes.remove(type)
        } else {
            selectedTypes.insert(type)
        }
    }

    /// Ids marcados como favoritos (espejo en memoria de SwiftData para que la
    /// fila reaccione sin consultar el store en cada render).
    private(set) var favoriteIDs: Set<Int> = []

    private let repository: PokemonRepository
    private let favoritesStore: FavoritesStore
    private let pageSize: Int
    private var nextOffset: Int? = 0

    init(repository: PokemonRepository,
         favoritesStore: FavoritesStore,
         pageSize: Int = 20) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        self.pageSize = pageSize
    }

    // MARK: - Favoritos

    /// Re-sincroniza los favoritos desde el store (llamar al aparecer la pantalla).
    func refreshFavorites() {
        favoriteIDs = Set(favoritesStore.fetchAll().map(\.id))
    }

    func isFavorite(_ pokemon: Pokemon) -> Bool {
        favoriteIDs.contains(pokemon.id)
    }

    func toggleFavorite(_ pokemon: Pokemon) {
        let nowFavorite = favoritesStore.toggle(id: pokemon.id, name: pokemon.name)
        if nowFavorite {
            favoriteIDs.insert(pokemon.id)
        } else {
            favoriteIDs.remove(pokemon.id)
        }
    }

    /// Punto de entrada de la vista; carga la primera página una sola vez.
    func onAppear() async {
        guard pokemons.isEmpty, state == .idle else { return }
        await loadFirstPage()
    }

    func loadFirstPage() async {
        state = .loading
        nextOffset = 0
        do {
            let page = try await repository.fetchPokemonList(limit: pageSize, offset: 0)
            pokemons = page.items
            nextOffset = page.nextOffset
            refreshFavorites()
            state = .loaded
        } catch {
            state = .error(Self.message(for: error))
        }
    }

    /// Carga la siguiente página al acercarse al final. No pagina mientras hay
    /// una búsqueda activa (el filtro es local sobre lo ya cargado).
    func loadNextPageIfNeeded(currentItem: Pokemon) async {
        guard !isFiltering,
              !isLoadingNextPage,
              let offset = nextOffset,
              pokemons.last?.id == currentItem.id else { return }

        await loadNextPage(offset: offset)
    }

    func retry() async {
        await loadFirstPage()
    }

    private func loadNextPage(offset: Int) async {
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }
        do {
            let page = try await repository.fetchPokemonList(limit: pageSize, offset: offset)
            pokemons.append(contentsOf: page.items)
            nextOffset = page.nextOffset
        } catch {
            // Fallamos en silencio en paginación para no romper la lista ya
            // cargada; el offset se conserva para reintentar al hacer scroll.
            nextOffset = offset
        }
    }

    // MARK: - Filtrado (estático y puro → fácil de testear)

    static func filter(_ pokemons: [Pokemon],
                       query: String,
                       types: Set<PokemonType> = []) -> [Pokemon] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return pokemons.filter { pokemon in
            matchesQuery(pokemon, term: term) && matchesTypes(pokemon, types: types)
        }
    }

    private static func matchesQuery(_ pokemon: Pokemon, term: String) -> Bool {
        guard !term.isEmpty else { return true }
        return pokemon.name.lowercased().contains(term)
            || pokemon.formattedNumber.lowercased().contains(term)
            || String(pokemon.id).contains(term)
            || pokemon.types.contains { $0.rawValue.contains(term) }
    }

    private static func matchesTypes(_ pokemon: Pokemon, types: Set<PokemonType>) -> Bool {
        guard !types.isEmpty else { return true }
        return !Set(pokemon.types).isDisjoint(with: types)
    }

    private static func message(for error: Error) -> String {
        (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
    }
}
