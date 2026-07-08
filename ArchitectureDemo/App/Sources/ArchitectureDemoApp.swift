import SwiftUI
import UserFeature

@main
struct ArchitectureDemoApp: App {
    var body: some Scene {
        WindowGroup {
            // Inject dependencies at the composition root
            UserListView(
                viewModel: UserListViewModel(
                    userRepository: LiveUserRepository()
                )
            )
        }
    }
}
