# ArchitectureDemo

Демо-проєкт для PDP — демонструє senior-level iOS архітектурні патерни: **Tuist + SPM Modularization + Modern MVVM**.

## Структура проєкту

```
ArchitectureDemo/
├── Project.swift              # Tuist manifest — замінює .xcodeproj
├── Tuist/
│   └── Config.swift           # Tuist конфіг
├── App/
│   └── Sources/
│       └── ArchitectureDemoApp.swift  # Composition Root
└── Packages/                  # SPM модулі
    ├── Core/                  # Доменні моделі та помилки (нуль залежностей)
    ├── Networking/            # HTTP клієнт, Endpoint (залежить від Core)
    └── UserFeature/           # UI + ViewModel + Repository (залежить від Core, Networking)
```

## Архітектурні принципи

### 1. Tuist — генерація проєкту
- `Project.swift` — вся конфігурація Xcode в Swift коді
- Немає конфліктів в .xcodeproj при merge
- Команда: `tuist generate` → генерує .xcworkspace

### 2. SPM Modular Architecture
Dependency graph (однонаправлений):
```
App → UserFeature → Networking → Core
                 ↘              ↗
                   Core ←──────
```
- `Core` — доменні моделі (`User`, `AppError`). Нуль залежностей від фреймворків.
- `Networking` — `APIClient` (actor), `Endpoint`. Залежить від Core.
- `UserFeature` — `UserListViewModel`, `UserListView`, `UserRepository`. Залежить від Core + Networking.

### 3. Modern MVVM (iOS 17+, Swift 6)
```swift
@Observable          // замість ObservableObject + @Published
@MainActor           // thread-safety
final class UserListViewModel {
    private let userRepository: UserRepositoryProtocol  // DI через протокол
    private var loadTask: Task<Void, Never>?             // Task management
}
```

**Ключові патерни:**
- `@Observable` + `@MainActor` замість старого `ObservableObject`
- Protocol-based DI (`UserRepositoryProtocol`) — легке мокування
- Structured concurrency — `Task` скасовується в `deinit`
- `Sendable` conformances для Swift 6 сумісності
- `.task {}` modifier для автоматичного скасування при закритті View

### 4. Swift Testing (modern)
```swift
@Suite("UserListViewModel Tests")
@MainActor
struct UserListViewModelTests {
    @Test("LoadUsers populates users on success")
    func loadUsersSuccess() async { ... }
}
```

## Як запустити
1. Встановити Tuist: `brew install tuist`
2. Згенерувати проєкт: `tuist generate`
3. Відкрити `ArchitectureDemo.xcworkspace`
4. Run на симуляторі iOS 17+
