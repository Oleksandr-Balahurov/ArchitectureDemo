import SwiftUI
import Core

public struct UserListView: View {
    @State private var viewModel: UserListViewModel

    public init(viewModel: UserListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.users.isEmpty {
                    ProgressView("Loading users...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.error {
                    ErrorView(error: error, onRetry: viewModel.retry)
                } else {
                    userList
                }
            }
            .navigationTitle("Users")
            .searchable(text: Binding(
                get: { viewModel.searchText },
                set: { viewModel.updateSearch($0) }
            ))
            .task {
                // Structured concurrency: task is auto-cancelled on view disappear
                viewModel.loadUsers()
            }
        }
    }

    @ViewBuilder
    private var userList: some View {
        List(viewModel.filteredUsers) { user in
            NavigationLink(destination: UserDetailView(user: user)) {
                UserRowView(user: user)
            }
        }
        .listStyle(.plain)
        .refreshable {
            viewModel.loadUsers()
        }
        .overlay {
            if viewModel.filteredUsers.isEmpty && !viewModel.isLoading {
                ContentUnavailableView(
                    "No Users Found",
                    systemImage: "person.slash",
                    description: Text("Try a different search term")
                )
            }
        }
    }
}

// MARK: - Subviews
struct UserRowView: View {
    let user: User

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(user.name)
                .font(.headline)
            Text("@\(user.username)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct UserDetailView: View {
    let user: User

    var body: some View {
        List {
            Section("Profile") {
                LabeledContent("Name", value: user.name)
                LabeledContent("Username", value: "@\(user.username)")
                LabeledContent("Email", value: user.email)
            }
        }
        .navigationTitle(user.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ErrorView: View {
    let error: AppError
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.red)
            Text(error.localizedDescription)
                .multilineTextAlignment(.center)
            Button("Retry", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    UserListView(
        viewModel: UserListViewModel(userRepository: MockUserRepository())
    )
}
