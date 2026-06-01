import Foundation
@testable import PokeDex

/// Doble de prueba del `PokemonRepository` para testear ViewModels sin red.
final class MockPokemonRepository: PokemonRepository {
    let listResult: Result<PokemonPage, APIError>
    let detailResult: Result<PokemonDetail, APIError>

    init(listResult: Result<PokemonPage, APIError>,
         detailResult: Result<PokemonDetail, APIError> = .failure(.invalidURL)) {
        self.listResult = listResult
        self.detailResult = detailResult
    }

    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage {
        try listResult.get()
    }

    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        try detailResult.get()
    }
}
