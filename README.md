# Offline-First iOS Task Manager

A SwiftUI sample app that demonstrates an offline-first architecture with MVVM, Core Data, and a repository synchronization layer.

The app can add, complete, and delete tasks without a network connection. Local changes are saved immediately in Core Data and synchronized with a remote data source when connectivity is restored. The included remote implementation is an in-memory mock, so no API keys or backend setup are required.

## Features

- SwiftUI task list, add-task sheet, and pull-to-refresh
- MVVM presentation and dependency composition
- Core Data persistence as the local source of truth
- Offline create, update, and soft-delete queue
- Automatic synchronization after network reconnection
- Manual synchronization with pull-to-refresh
- Last-write-wins conflict resolution using `updatedAt`
- Pending-change count and online/offline status
- In-memory mock remote API for quick experimentation

## Architecture

```text
View
  └── TaskListViewModel
        └── TaskRepository
              ├── TaskLocalDataSource  → Core Data
              └── TaskRemoteDataSource → Mock in-memory backend
```

- **SwiftUI Views** render task state and send user actions to the view model.
- **TaskListViewModel** owns presentation state, connectivity, loading, and synchronization triggers.
- **TaskRepository** coordinates local and remote data sources and defines synchronization rules.
- **TaskLocalDataSource** reads and writes the `CDTask` Core Data entity.
- **TaskRemoteDataSource** defines the backend contract. `MockTaskRemoteDataSource` provides a test implementation.
- **AppContainer** acts as the composition root and creates the app's dependencies.
- **NetworkMonitor** publishes connectivity changes with `NWPathMonitor`.

## Synchronization Behavior

Every task stores one of three synchronization states:

| State | Meaning |
|---|---|
| `synced` | Stored locally and confirmed by the remote source |
| `pendingCreateOrUpdate` | A create or update needs to be pushed |
| `pendingDelete` | A deletion needs to be pushed and removed locally |

Writes happen in Core Data first, so the UI remains responsive and usable offline. The repository then:

1. Pushes pending creates and updates to the remote data source.
2. Pushes pending deletions and removes them from Core Data.
3. Fetches remote tasks and compares `updatedAt` timestamps.
4. Keeps the newer item when local and remote versions differ.

Synchronization starts after a local change and automatically again when the network monitor detects a reconnection.

> This project is a learning sample. The mock remote source is not persisted across app launches. Replace it with a real `URLSession` implementation for production use.

## Project Structure

```text
OfflineFirstProject/
├── Assets.xcassets/
├── DI/
│   └── AppContainer.swift
├── Model/
│   └── TaskItem.swift
├── Networking/
│   ├── NetworkMonitor.swift
│   └── TaskRemoteDataSource.swift
├── Persistence/
│   ├── CoreDataStack.swift
│   ├── TaskLocalDataSource.swift
│   └── OfflineFirstModel.xcdatamodeld
├── Repository/
│   └── TaskRepository.swift
├── ViewModel/
│   └── TaskListViewModel.swift
├── Views/
│   ├── AddTaskView.swift
│   └── TaskRowView.swift
├── ContentView.swift
└── OfflineFirstProjectApp.swift
```

## Requirements

- macOS with Xcode 16 or later
- iOS 17 or later for the Swift Observation APIs used by the project
- An iOS Simulator or physical iOS device

## Getting Started

1. Clone the repository:

   ```bash
   git clone https://github.com/SandeepNIOS97/offline-first-ios-coredata-mvvm.git
   cd offline-first-ios-coredata-mvvm
   ```

2. Open the project:

   ```bash
   open OfflineFirstProject.xcodeproj
   ```

3. Select an iOS Simulator or a connected device.
4. Build and run the app with **⌘R**.

You can test offline behavior from the iOS Simulator using **I/O → Network Link Conditioner** or by disabling the host network connection.

## Using a Real Backend

Implement `TaskRemoteDataSourceProtocol` with `URLSession` or your preferred networking library:

```swift
protocol TaskRemoteDataSourceProtocol {
    func fetchAll() async throws -> [TaskItem]
    func upsert(_ item: TaskItem) async throws
    func delete(id: UUID) async throws
}
```

Then update `AppContainer` to inject that implementation instead of `MockTaskRemoteDataSource`:

```swift
let repository = TaskRepository(
    local: TaskLocalDataSource(stack: stack),
    remote: YourTaskRemoteDataSource()
)
```

## Testing the Conflict Strategy

The repository performs last-write-wins conflict resolution:

- Pending local changes are protected during the pull phase.
- Remote records do not overwrite a local record with a newer `updatedAt` value.
- Equal timestamps currently keep the local record.

For a production system, consider adding server clocks or revision tokens, conflict auditing, retry backoff, and authenticated API requests.

## Limitations

- The mock backend stores data only in memory.
- There is no retry queue or persistence for in-flight remote failures beyond the Core Data pending state.
- Network monitoring is started by `NetworkMonitor` and restarts synchronization only when connectivity changes from offline to online.
- Conflict resolution is timestamp-based and does not merge fields.
- The sample has no automated test target.

## License

No license is currently specified. Add a license if you intend others to reuse or distribute this project.
