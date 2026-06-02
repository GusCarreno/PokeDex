//
//  APIClient.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Generic HTTP client based on `URLSession + async/await`. No third parties.
protocol APIClient: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

/// Default implementation against the PokéAPI.
///
/// - The session uses an on-disk `URLCache` to cache JSON responses; images are
///   cached separately in `ImageCache`.
/// - Retries transient errors (offline, transport failures, and 5xx) with
///   exponential backoff. It does not retry 4xx or decoding errors.
/// - It's `Sendable` because it's composed solely of `Sendable` values and creates
///   the decoder per request.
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
                throw APIError.transport("Unexpected server response.")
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

    /// Session with on-disk cache for JSON responses.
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
