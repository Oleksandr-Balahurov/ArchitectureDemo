import Foundation
import Core

// MARK: - Protocol-based API Client for easy mocking in tests

public protocol APIClientProtocol: Sendable {
    func fetch<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

public actor APIClient: APIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    public func fetch<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.urlRequest()

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.networkError(underlying: "Invalid response")
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw AppError.decodingError
            }
        case 401:
            throw AppError.unauthorized
        case 404:
            throw AppError.notFound
        default:
            throw AppError.networkError(underlying: "HTTP \(httpResponse.statusCode)")
        }
    }
}
