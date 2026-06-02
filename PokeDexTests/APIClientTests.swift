//
//  APIClientTests.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Testing
import Foundation
@testable import PokeDex

// Serial: these tests share the static handler of StubURLProtocol.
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

    @Test("2xx + valid JSON → decodes")
    func success_decodes() async throws {
        StubURLProtocol.setHandler { _ in (200, Data(#"{ "name": "ditto" }"#.utf8)) }
        defer { StubURLProtocol.setHandler(nil) }

        let result: Echo = try await makeSUT().request(.pokemonDetail(id: 132))
        #expect(result == Echo(name: "ditto"))
    }

    @Test("4xx → requestFailed and does NOT retry")
    func clientError_noRetry() async {
        let counter = AttemptCounter()
        StubURLProtocol.setHandler { _ in counter.increment(); return (404, Data()) }
        defer { StubURLProtocol.setHandler(nil) }

        let sut = makeSUT(maxRetries: 3)
        await #expect(throws: APIError.requestFailed(statusCode: 404)) {
            let _: Echo = try await sut.request(.pokemonDetail(id: 1))
        }
        #expect(counter.count == 1) // no retries on 4xx
    }

    @Test("Invalid JSON → decoding")
    func badJSON_decodingError() async {
        StubURLProtocol.setHandler { _ in (200, Data("i am not json".utf8)) }
        defer { StubURLProtocol.setHandler(nil) }

        await #expect(throws: APIError.self) {
            let _: Echo = try await makeSUT().request(.pokemonDetail(id: 1))
        }
    }

    @Test("Offline → APIError.offline")
    func offline_mapsError() async {
        StubURLProtocol.setHandler { _ in throw URLError(.notConnectedToInternet) }
        defer { StubURLProtocol.setHandler(nil) }

        await #expect(throws: APIError.offline) {
            let _: Echo = try await makeSUT().request(.pokemonDetail(id: 1))
        }
    }

    @Test("Transient 5xx: retries then succeeds")
    func retries_thenSucceeds() async throws {
        let counter = AttemptCounter()
        StubURLProtocol.setHandler { _ in
            let attempt = counter.increment()
            return attempt < 3
                ? (503, Data())                                   // fails the first 2
                : (200, Data(#"{ "name": "ditto" }"#.utf8))       // succeeds on the 3rd
        }
        defer { StubURLProtocol.setHandler(nil) }

        let result: Echo = try await makeSUT(maxRetries: 2).request(.pokemonDetail(id: 1))
        #expect(result == Echo(name: "ditto"))
        #expect(counter.count == 3) // 1 attempt + 2 retries
    }

    @Test("Persistent 5xx: exhausts retries and propagates the error")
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
