import Testing
import Core
@testable import UserFeature

// MARK: - Swift Testing (modern, replaces XCTestCase)
// Demonstrates: protocol mocking, async test support, structured assertions

@Suite("UserListViewModel Tests")
@MainActor
struct UserListViewModelTests {

    // MARK: - Helpers
    func makeSUT(repository: UserRepositoryProtocol = MockUserRepository()) -> UserListViewModel {
        UserListViewModel(userRepository: repository)
    }

    // MARK: - Loading state
    @Test("Initial state is empty and not loading")
    func initialState() {
        let sut = makeSUT()
        #expect(sut.users.isEmpty)
        #expect(!sut.isLoading)
        #expect(sut.error == nil)
    }

    @Test("LoadUsers populates users on success")
    func loadUsersSuccess() async {
        let sut = makeSUT(repository: MockUserRepository())
        sut.loadUsers()

        // Wait for async task
        try? await Task.sleep(for: .milliseconds(600))

        #expect(!sut.users.isEmpty)
        #expect(sut.error == nil)
        #expect(!sut.isLoading)
    }

    @Test("LoadUsers sets error on failure")
    func loadUsersFailure() async {
        let sut = makeSUT(repository: FailingUserRepository())
        sut.loadUsers()

        try? await Task.sleep(for: .milliseconds(100))

        #expect(sut.error != nil)
        #expect(sut.users.isEmpty)
    }

    // MARK: - Search filtering
    @Test("Search filters users by name")
    func searchFiltersByName() async {
        let sut = makeSUT()
        sut.loadUsers()
        try? await Task.sleep(for: .milliseconds(600))

        sut.updateSearch("Leanne")
        #expect(sut.filteredUsers.count == 1)
        #expect(sut.filteredUsers.first?.name == "Leanne Graham")
    }

    @Test("Empty search returns all users")
    func emptySearchReturnsAll() async {
        let sut = makeSUT()
        sut.loadUsers()
        try? await Task.sleep(for: .milliseconds(600))

        sut.updateSearch("")
        #expect(sut.filteredUsers.count == sut.users.count)
    }
}

// MARK: - Failing mock for error testing
struct FailingUserRepository: UserRepositoryProtocol {
    func fetchUsers() async throws -> [User] {
        throw AppError.networkError(underlying: "Test failure")
    }
    func fetchUser(id: Int) async throws -> User {
        throw AppError.networkError(underlying: "Test failure")
    }
}
