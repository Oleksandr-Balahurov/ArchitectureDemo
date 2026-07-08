import Foundation

public struct Endpoint: Sendable {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]

    public init(path: String, method: HTTPMethod = .get, queryItems: [URLQueryItem] = []) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
    }

    func urlRequest() throws -> URLRequest {
        var components = URLComponents(string: "https://jsonplaceholder.typicode.com")!
        components.path = path
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        return request
    }
}

public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

// MARK: - Predefined endpoints
public extension Endpoint {
    static let users = Endpoint(path: "/users")
    static func user(id: Int) -> Endpoint {
        Endpoint(path: "/users/\(id)")
    }
}
