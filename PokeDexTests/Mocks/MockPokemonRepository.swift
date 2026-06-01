import Foundation
@testable import PokeDex

/// Doble de prueba del `PokemonRepository` para testear ViewModels sin red.
final class MockPokemonRepository: PokemonRepository {
    let listResult: Result<PokemonPage, APIError>
    let detailResult: Result<PokemonDetail, APIError>
    let evolutionResult: Result<[EvolutionStage], APIError>

    init(listResult: Result<PokemonPage, APIError>,
         detailResult: Result<PokemonDetail, APIError> = .failure(.invalidURL),
         evolutionResult: Result<[EvolutionStage], APIError> = .success([])) {
        self.listResult = listResult
        self.detailResult = detailResult
        self.evolutionResult = evolutionResult
    }

    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage {
        try listResult.get()
    }

    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        try detailResult.get()
    }

    func fetchEvolutionChain(forPokemonID id: Int) async throws -> [EvolutionStage] {
        try evolutionResult.get()
    }
}
