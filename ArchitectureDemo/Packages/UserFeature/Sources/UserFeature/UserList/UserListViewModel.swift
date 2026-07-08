import Foundation
import Core

// MARK: - Modern MVVM ViewModel using @Observable (Swift 5.9+, iOS 17+)
// Key Senior-level patterns demonstrated:
// 1. @Observable instead of ObservableObject + @Published (modern approach)
// 2. Sendable conformance for Swift 6 concurrency safety
// 3. Protocol-based dependency injection (testable)
// 4. Structured concurrency with Task management
// 5. Proper error handling and state machine

@Observable
@MainActor
public final class UserListViewModel {
    // MARK: - State
    public private(set) var users: [User] = []
    public private(set) var isLoading = false
    public private(set) var error: AppError?
    public private(set) var searchText = ""

    // MARK: - Computed
    public var filteredUsers: [User] {
        guard !searchText.isEmpty else { return users }
        return users.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.username.localizedCaseInsensitiveContains(searchText)
        }
    }

    // MARK: - Dependencies (injected via protocol — easy to mock)
    private let userRepository: UserRepositoryProtocol

    // MARK: - Task management
    private var loadTask: Task<Void, Never>?

    public init(userRepository: UserRepositoryProtocol) {
        self.userRepository = userRepository
    }

    // MARK: - Intent: Load users
    public func loadUsers() {
        loadTask?.cancel()
        loadTask = Task {
            await performLoad()
        }
    }

    // MARK: - Intent: Search
    public func updateSearch(_ text: String) {
        searchText = text
    }

    // MARK: - Intent: Retry
    public func retry() {
        error = nil
        loadUsers()
    }

    // MARK: - Private
    private func performLoad() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            // Structured concurrency — await a single async call
            let fetchedUsers = try await userRepository.fetchUsers()

            // Check for cancellation before updating state
            guard !Task.isCancelled else { return }

            users = fetchedUsers
        } catch let appError as AppError {
            guard !Task.isCancelled else { return }
            error = appError
        } catch {
            guard !Task.isCancelled else { return }
            self.error = .networkError(underlying: error.localizedDescription)
        }
    }
}
