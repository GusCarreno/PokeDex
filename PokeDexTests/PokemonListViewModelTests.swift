import Testing
import Foundation
@testable import PokeDex

@MainActor
@Suite("PokemonListViewModel")
struct PokemonListViewModelTests {

    private func pokemon(_ id: Int, _ name: String, _ types: [PokemonType]) -> Pokemon {
        Pokemon(id: id, name: name, types: types, imageURL: nil)
    }

    @Test("loadFirstPage: idle → loaded y publica los pokémon")
    func loadFirstPage_loaded() async {
        let page = PokemonPage(items: [pokemon(1, "bulbasaur", [.grass])], nextOffset: 2)
        let sut = PokemonListViewModel(repository: MockPokemonRepository(listResult: .success(page)))

        #expect(sut.state == .idle)

        await sut.loadFirstPage()

        #expect(sut.state == .loaded)
        #expect(sut.pokemons.count == 1)
        #expect(sut.pokemons.first?.name == "bulbasaur")
    }

    @Test("loadFirstPage: idle → error cuando el repositorio falla")
    func loadFirstPage_error() async {
        let sut = PokemonListViewModel(
            repository: MockPokemonRepository(listResult: .failure(.requestFailed(statusCode: 500)))
        )

        await sut.loadFirstPage()

        if case .error = sut.state {
            // ok
        } else {
            Issue.record("Se esperaba estado .error, fue \(sut.state)")
        }
        #expect(sut.pokemons.isEmpty)
    }

    @Test("Búsqueda: filtra por nombre, tipo y número")
    func search_filtersByAnyElement() {
        let list = [
            pokemon(1, "bulbasaur", [.grass, .poison]),
            pokemon(4, "charmander", [.fire])
        ]

        #expect(PokemonListViewModel.filter(list, query: "char").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "poison").map(\.id) == [1])
        #expect(PokemonListViewModel.filter(list, query: "fire").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "#004").map(\.id) == [4])
        #expect(PokemonListViewModel.filter(list, query: "").count == 2)
    }
}
