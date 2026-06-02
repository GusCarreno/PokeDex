//
//  MockAPIClient.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation
@testable import PokeDex

/// Test double of `APIClient`. It is an `actor` to serialize the recording of
/// calls (the repository fires detail requests in parallel).
/// Returns JSON pre-loaded by path, or an error if configured.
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
