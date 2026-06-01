import Foundation

/// Cliente HTTP genérico basado en `URLSession + async/await`. Sin terceros.
protocol APIClient: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

/// Implementación por defecto contra la PokéAPI.
///
/// - La sesión usa un `URLCache` en disco para cachear las respuestas JSON; las
///   imágenes se cachean aparte en `ImageCache`.
/// - Reintenta errores transitorios (sin conexión, fallos de transporte y 5xx)
///   con backoff exponencial. No reintenta 4xx ni errores de decodificación.
/// - Es `Sendable` por componerse solo de valores `Sendable` y crear el decoder
///   por petición.
final class DefaultAPIClient: APIClient {
    private let session: URLSession
    private let baseURL: URL
    private let maxRetries: Int
    private let retryBaseDelay: Duration

    init(baseURL: URL = URL(string: "https://pokeapi.co/api/v2")!,
         session: URLSession = DefaultAPIClient.makeDefaultSession(),
         maxRetries: Int = 2,
         retryBaseDelay: Duration = .milliseconds(300)) {
        self.baseURL = baseURL
        self.session = session
        self.maxRetries = maxRetries
        self.retryBaseDelay = retryBaseDelay
    }

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        guard let url = endpoint.url(baseURL: baseURL) else {
            throw APIError.invalidURL
        }

        var attempt = 0
        while true {
            do {
                return try await perform(url)
            } catch let error as APIError where Self.isRetryable(error) && attempt < maxRetries {
                attempt += 1
                try? await Task.sleep(for: backoff(forAttempt: attempt))
                continue
            }
        }
    }

    // MARK: - Internals

    private func perform<T: Decodable & Sendable>(_ url: URL) async throws -> T {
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
        } catch let urlError as URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                throw APIError.offline
            default:
                throw APIError.transport(urlError.localizedDescription)
            }
        } catch {
            throw APIError.transport(error.localizedDescription)
        }
    }

    private func backoff(forAttempt attempt: Int) -> Duration {
        retryBaseDelay * (1 << (attempt - 1)) // 1x, 2x, 4x, ...
    }

    static func isRetryable(_ error: APIError) -> Bool {
        switch error {
        case .offline, .transport:
            return true
        case .requestFailed(let statusCode):
            return (500..<600).contains(statusCode)
        case .invalidURL, .decoding:
            return false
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
