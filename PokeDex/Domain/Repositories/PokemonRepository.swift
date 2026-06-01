import Foundation

/// Contrato del repositorio de Pokémon. Lo define el dominio y lo implementa la
/// capa de datos, que recibe el `APIClient` (inversión de dependencias).
protocol PokemonRepository: Sendable {
    /// Página del listado, ya enriquecida con tipos e imagen.
    func fetchPokemonList(limit: Int, offset: Int) async throws -> PokemonPage

    /// Detalle completo de un Pokémon por su id.
    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail

    /// Cadena evolutiva (aplanada) a la que pertenece el Pokémon.
    func fetchEvolutionChain(forPokemonID id: Int) async throws -> [EvolutionStage]
}
