import Foundation

// MARK: - Domain Model
// Core module owns the domain models — no dependencies on UI or Networking

public struct User: Identifiable, Sendable, Equatable {
    public let id: Int
    public let name: String
    public let email: String
    public let username: String

    public init(id: Int, name: String, email: String, username: String) {
        self.id = id
        self.name = name
        self.email = email
        self.username = username
    }
}
