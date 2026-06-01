import Foundation

/// Errores normalizados de la capa de red.
enum APIError: Error, Equatable, LocalizedError {
    case invalidURL
    case requestFailed(statusCode: Int)
    case offline
    case transport(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "La URL de la petición no es válida."
        case .requestFailed(let statusCode):
            return "El servidor respondió con un error (código \(statusCode))."
        case .offline:
            return "Parece que no tienes conexión a internet."
        case .transport(let message):
            return "Problema de conexión: \(message)"
        case .decoding(let message):
            return "No se pudo procesar la respuesta: \(message)"
        }
    }
}
