import Foundation

/// Cliente HTTP genérico basado en `URLSession + async/await`. Sin terceros.
protocol APIClient: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

/// Implementación por defecto contra la PokéAPI.
///
/// La sesión usa un `URLCache` en disco para cachear las respuestas JSON; las
/// imágenes se cachean aparte en `ImageCache`. Es `Sendable` por componerse solo
/// de valores `Sendable` (`URLSession`, `URL`) y crear el decoder por petición.
final class DefaultAPIClient: APIClient {
    private let session: URLSession
    private let baseURL: URL

    init(baseURL: URL = URL(string: "https://pokeapi.co/api/v2")!,
         session: URLSession = DefaultAPIClient.makeDefaultSession()) {
        self.baseURL = baseURL
        self.session = session
    }

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        guard let url = endpoint.url(baseURL: baseURL) else {
            throw APIError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let http = response as? HTTPURLResponse else {
                throw APIError.transport("Respuesta inesperada del servidor.")
            }
            guard (200..<300).contains(http.statusCode) else {
                throw APIError.requestFailed(statusCode: http.statusCode)
            }

            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw APIError.decoding(error.localizedDescription)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.transport(error.localizedDescription)
        }
    }

    /// Sesión con caché en disco para las respuestas JSON.
    static func makeDefaultSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = URLCache(
            memoryCapacity: 10 * 1024 * 1024,   // 10 MB
            diskCapacity: 50 * 1024 * 1024,     // 50 MB
            directory: nil
        )
        return URLSession(configuration: configuration)
    }
}
