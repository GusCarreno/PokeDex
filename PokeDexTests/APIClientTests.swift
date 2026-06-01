import Testing
import Foundation
@testable import PokeDex

// Serial: estas pruebas comparten el handler estático de StubURLProtocol.
@Suite("DefaultAPIClient", .serialized)
struct APIClientTests {

    private struct Echo: Decodable, Sendable, Equatable {
        let name: String
    }

    private func makeSUT(maxRetries: Int = 0) -> DefaultAPIClient {
        DefaultAPIClient(
            session: StubURLProtocol.makeSession(),
            maxRetries: maxRetries,
            retryBaseDelay: .zero
        )
    }

    @Test("2xx + JSON válido → decodifica")
    func success_decodes() async throws {
        StubURLProtocol.setHandler { _ in (200, Data(#"{ "name": "ditto" }"#.utf8)) }
        defer { StubURLProtocol.setHandler(nil) }

        let result: Echo = try await makeSUT().request(.pokemonDetail(id: 132))
        #expect(result == Echo(name: "ditto"))
    }

    @Test("4xx → requestFailed y NO reintenta")
    func clientError_noRetry() async {
        let counter = AttemptCounter()
        StubURLProtocol.setHandler { _ in counter.increment(); return (404, Data()) }
        defer { StubURLProtocol.setHandler(nil) }

        let sut = makeSUT(maxRetries: 3)
        await #expect(throws: APIError.requestFailed(statusCode: 404)) {
            let _: Echo = try await sut.request(.pokemonDetail(id: 1))
        }
        #expect(counter.count == 1) // sin reintentos en 4xx
    }

    @Test("JSON inválido → decoding")
    func badJSON_decodingError() async {
        StubURLProtocol.setHandler { _ in (200, Data("no soy json".utf8)) }
        defer { StubURLProtocol.setHandler(nil) }

        await #expect(throws: APIError.self) {
            let _: Echo = try await makeSUT().request(.pokemonDetail(id: 1))
        }
    }

    @Test("Sin conexión → APIError.offline")
    func offline_mapsError() async {
        StubURLProtocol.setHandler { _ in throw URLError(.notConnectedToInternet) }
        defer { StubURLProtocol.setHandler(nil) }

        await #expect(throws: APIError.offline) {
            let _: Echo = try await makeSUT().request(.pokemonDetail(id: 1))
        }
    }

    @Test("5xx transitorio: reintenta y termina con éxito")
    func retries_thenSucceeds() async throws {
        let counter = AttemptCounter()
        StubURLProtocol.setHandler { _ in
            let attempt = counter.increment()
            return attempt < 3
                ? (503, Data())                                   // falla los 2 primeros
                : (200, Data(#"{ "name": "ditto" }"#.utf8))       // éxito al 3.º
        }
        defer { StubURLProtocol.setHandler(nil) }

        let result: Echo = try await makeSUT(maxRetries: 2).request(.pokemonDetail(id: 1))
        #expect(result == Echo(name: "ditto"))
        #expect(counter.count == 3) // 1 intento + 2 reintentos
    }

    @Test("5xx persistente: agota reintentos y propaga el error")
    func retries_exhausted() async {
        let counter = AttemptCounter()
        StubURLProtocol.setHandler { _ in counter.increment(); return (500, Data()) }
        defer { StubURLProtocol.setHandler(nil) }

        await #expect(throws: APIError.requestFailed(statusCode: 500)) {
            let _: Echo = try await makeSUT(maxRetries: 2).request(.pokemonDetail(id: 1))
        }
        #expect(counter.count == 3)
    }
}
