import Foundation

/// Implementación del `PokemonRepository` contra la PokéAPI.
///
/// El listado (`/pokemon`) solo trae nombre + URL, así que por cada elemento se
/// pide su detalle (`/pokemon/{id}`) **en paralelo** con un `TaskGroup`,
/// preservando el orden, para obtener tipos e imagen.
final class PokemonRepositoryImpl: PokemonRepository {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage {
        let response: PokemonListResponseDTO = try await apiClient.request(
            .pokemonList(limit: limit, offset: offset)
        )

        let ids = response.results.compactMap(\.id)
        let items = try await fetchDetails(ids: ids)

        let nextOffset = response.next != nil ? offset + limit : nil
        return PokemonPage(items: items, nextOffset: nextOffset)
    }

    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        let dto: PokemonDetailDTO = try await apiClient.request(.pokemonDetail(id: id))
        return PokemonMapper.mapToDetail(dto)
    }

    func fetchEvolutionChain(forPokemonID id: Int) async throws -> [EvolutionStage] {
        let species: PokemonSpeciesDTO = try await apiClient.request(.pokemonSpecies(id: id))
        guard let chainID = EvolutionMapper.chainID(from: species) else {
            throw APIError.decoding("URL de cadena evolutiva inválida.")
        }
        let chain: EvolutionChainDTO = try await apiClient.request(.evolutionChain(id: chainID))
        return EvolutionMapper.flatten(chain)
    }

    /// Descarga los detalles en paralelo y los devuelve en el mismo orden que los ids.
    private func fetchDetails(ids: [Int]) async throws -> [Pokemon] {
        let apiClient = self.apiClient

        return try await withThrowingTaskGroup(of: (Int, Pokemon).self) { group in
            for (index, id) in ids.enumerated() {
                group.addTask {
                    let dto: PokemonDetailDTO = try await apiClient.request(.pokemonDetail(id: id))
                    return (index, PokemonMapper.mapToPokemon(dto))
                }
            }

            var ordered = [Pokemon?](repeating: nil, count: ids.count)
            for try await (index, pokemon) in group {
                ordered[index] = pokemon
            }
            return ordered.compactMap { $0 }
        }
    }
}
