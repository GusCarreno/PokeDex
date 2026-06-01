import Foundation
@testable import PokeDex

/// Doble de prueba del `APIClient`. Es un `actor` para serializar el registro de
/// llamadas (el repositorio dispara peticiones de detalle en paralelo).
/// Devuelve JSON pre-cargado por path, o un error si se configura.
actor MockAPIClient: APIClient {
    private let responses: [String: Data]
    private let error: APIError?
    private(set) var requestedPaths: [String] = []

    init(responses: [String: Data] = [:], error: APIError? = nil) {
        self.responses = responses
        self.error = error
    }

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        requestedPaths.append(endpoint.path)

        if let error { throw error }
        guard let data = responses[endpoint.path] else {
            throw APIError.requestFailed(statusCode: 404)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
