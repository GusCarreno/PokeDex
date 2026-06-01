import Foundation

/// Traduce los DTOs de red a modelos de dominio (sin JSON keys hacia arriba).
enum PokemonMapper {
    /// Detalle → modelo de listado (`Pokemon`).
    static func mapToPokemon(_ dto: PokemonDetailDTO) -> Pokemon {
        Pokemon(
            id: dto.id,
            name: dto.name,
            types: mapTypes(dto.types),
            imageURL: imageURL(from: dto.sprites)
        )
    }

    /// Detalle → modelo de detalle (`PokemonDetail`).
    static func mapToDetail(_ dto: PokemonDetailDTO) -> PokemonDetail {
        PokemonDetail(
            id: dto.id,
            name: dto.name,
            types: mapTypes(dto.types),
            imageURL: imageURL(from: dto.sprites),
            heightDecimeters: dto.height,
            weightHectograms: dto.weight,
            baseExperience: dto.baseExperience,
            abilities: dto.abilities.map { $0.ability.name },
            stats: dto.stats.map { PokemonStat(name: $0.stat.name, value: $0.baseStat) }
        )
    }

    // MARK: - Helpers

    private static func mapTypes(_ slots: [TypeSlotDTO]) -> [PokemonType] {
        slots.sorted { $0.slot < $1.slot }
            .map { PokemonType(apiName: $0.type.name) }
    }

    /// Prioriza el "official artwork" (mayor calidad) y cae al sprite por defecto.
    private static func imageURL(from sprites: SpritesDTO) -> URL? {
        let string = sprites.other?.officialArtwork?.frontDefault ?? sprites.frontDefault
        return string.flatMap(URL.init(string:))
    }
}
