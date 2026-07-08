import Foundation
import Core
import Networking

// MARK: - Repository Protocol (enables easy mocking in tests)
public protocol UserRepositoryProtocol: Sendable {
    func fetchUsers() async throws -> [User]
    func fetchUser(id: Int) async throws -> User
}

// MARK: - DTO (Data Transfer Object — lives in Networking layer, not domain)
struct UserDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let email: String
    let username: String

    func toDomain() -> User {
        User(id: id, name: name, email: email, username: username)
    }
}

// MARK: - Live implementation using real API
public struct LiveUserRepository: UserRepositoryProtocol {
    private let apiClient: APIClientProtocol

    public init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    public func fetchUsers() async throws -> [User] {
        let dtos: [UserDTO] = try await apiClient.fetch(.users)
        return dtos.map { $0.toDomain() }
    }

    public func fetchUser(id: Int) async throws -> User {
        let dto: UserDTO = try await apiClient.fetch(.user(id: id))
        return dto.toDomain()
    }
}

// MARK: - Mock for Previews and Tests
public struct MockUserRepository: UserRepositoryProtocol {
    public init() {}

    public func fetchUsers() async throws -> [User] {
        try await Task.sleep(for: .milliseconds(500)) // Simulate network delay
        return User.mockList
    }

    public func fetchUser(id: Int) async throws -> User {
        guard let user = User.mockList.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return user
    }
}

// MARK: - Mock data
extension User {
    static let mockList: [User] = [
        User(id: 1, name: "Leanne Graham", email: "sincere@april.biz", username: "Bret"),
        User(id: 2, name: "Ervin Howell", email: "shanna@melissa.tv", username: "Antonette"),
        User(id: 3, name: "Clementine Bauch", email: "nathan@yesenia.net", username: "Samantha"),
    ]
}
