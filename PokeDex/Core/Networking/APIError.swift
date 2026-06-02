//
//  APIError.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Normalized errors from the networking layer.
enum APIError: Error, Equatable, LocalizedError {
    case invalidURL
    case requestFailed(statusCode: Int)
    case offline
    case transport(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .requestFailed(let statusCode):
            return "The server responded with an error (code \(statusCode))."
        case .offline:
            return "It looks like you’re offline."
        case .transport(let message):
            return "Connection problem: \(message)"
        case .decoding(let message):
            return "Couldn’t process the response: \(message)"
        }
    }
}
