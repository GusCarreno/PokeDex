import Testing
import Foundation
@testable import PokeDex

@MainActor
@Suite("Favorites")
struct FavoritesTests {

    @Test("FavoritesStore: toggle alterna y persiste el estado")
    func store_toggle() {
        let store = SwiftDataTestSupport.makeStore()

        #expect(store.isFavorite(id: 1) == false)

        let added = store.toggle(id: 1, name: "bulbasaur")
        #expect(added == true)
        #expect(store.isFavorite(id: 1))
        #expect(store.fetchAll().count == 1)

        let removed = store.toggle(id: 1, name: "bulbasaur")
        #expect(removed == false)
        #expect(store.isFavorite(id: 1) == false)
        #expect(store.fetchAll().isEmpty)
    }

    @Test("FavoritesStore: fetchAll ordena por addedAt descendente")
    func store_fetchAll_sortedByDateDesc() {
        let context = SwiftDataTestSupport.makeInMemoryContext()
        let store = FavoritesStore(modelContext: context)

        context.insert(FavoritePokemon(id: 1, name: "bulbasaur",
                                       addedAt: Date(timeIntervalSince1970: 100)))
        context.insert(FavoritePokemon(id: 4, name: "charmander",
                                       addedAt: Date(timeIntervalSince1970: 200)))
        try? context.save()

        #expect(store.fetchAll().map(\.id) == [4, 1]) // el más reciente primero
    }

    @Test("FavoritesViewModel: reload publica favoritos y remove los borra")
    func viewModel_reloadAndRemove() {
        let store = SwiftDataTestSupport.makeStore()
        store.toggle(id: 1, name: "bulbasaur")
        store.toggle(id: 4, name: "charmander")

        let sut = FavoritesViewModel(favoritesStore: store)
        sut.reload()
        #expect(sut.favorites.count == 2)

        sut.remove(at: IndexSet(integer: 0))
        #expect(sut.favorites.count == 1)
        #expect(store.fetchAll().count == 1)
    }
}
