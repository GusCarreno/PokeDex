import Foundation

/// Describe un endpoint relativo a la `baseURL` del `APIClient`.
struct Endpoint: Sendable {
    let path: String
    let queryItems: [URLQueryItem]

    init(path: String, queryItems: [URLQueryItem] = []) {
        self.path = path
        self.queryItems = queryItems
    }

    /// Construye la URL absoluta combinando `baseURL` + path + query.
    func url(baseURL: URL) -> URL? {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else { return nil }

        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        return components.url
    }
}

// MARK: - Endpoints de la PokéAPI

extension Endpoint {
    /// `GET /pokemon?limit=&offset=`
    static func pokemonList(limit: Int, offset: Int) -> Endpoint {
        Endpoint(
            path: "pokemon",
            queryItems: [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset))
            ]
        )
    }

    /// `GET /pokemon/{id}`
    static func pokemonDetail(id: Int) -> Endpoint {
        Endpoint(path: "pokemon/\(id)")
    }

    /// `GET /pokemon-species/{id}`
    static func pokemonSpecies(id: Int) -> Endpoint {
        Endpoint(path: "pokemon-species/\(id)")
    }

    /// `GET /evolution-chain/{id}`
    static func evolutionChain(id: Int) -> Endpoint {
        Endpoint(path: "evolution-chain/\(id)")
    }
}
