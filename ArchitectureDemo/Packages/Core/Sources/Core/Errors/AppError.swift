import Foundation

public enum AppError: LocalizedError, Sendable {
    case networkError(underlying: String)
    case decodingError
    case notFound
    case unauthorized

    public var errorDescription: String? {
        switch self {
        case .networkError(let message): return "Network error: \(message)"
        case .decodingError: return "Failed to parse server response"
        case .notFound: return "Resource not found"
        case .unauthorized: return "Unauthorized access"
        }
    }
}
