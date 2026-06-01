import Foundation

/// Aplana la cadena evolutiva (estructura recursiva) a una lista ordenada de
/// etapas. En cadenas con ramas (p. ej. Eevee) se recorre en profundidad.
enum EvolutionMapper {
    /// Id de la cadena evolutiva a partir de la URL de `/pokemon-species`.
    static func chainID(from species: PokemonSpeciesDTO) -> Int? {
        resourceID(from: species.evolutionChain.url)
    }

    static func flatten(_ dto: EvolutionChainDTO) -> [EvolutionStage] {
        var stages: [EvolutionStage] = []

        func walk(_ link: ChainLinkDTO) {
            if let id = resourceID(from: link.species.url) {
                stages.append(
                    EvolutionStage(
                        id: id,
                        name: link.species.name,
                        imageURL: officialArtworkURL(id: id)
                    )
                )
            }
            link.evolvesTo.forEach(walk)
        }

        walk(dto.chain)
        return stages
    }

    /// Artwork oficial derivado del id (evita una petición extra por etapa).
    static func officialArtworkURL(id: Int) -> URL? {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")
    }

    /// Extrae el id final de una URL de recurso de la PokéAPI (".../{id}/").
    static func resourceID(from url: String) -> Int? {
        url.split(separator: "/").last(where: { !$0.isEmpty }).flatMap { Int($0) }
    }
}
