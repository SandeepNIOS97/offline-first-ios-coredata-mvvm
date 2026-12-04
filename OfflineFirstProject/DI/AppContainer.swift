//
//  AppContainer.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import Foundation

/// Composition root - wires dependencies for the app.
@MainActor
enum AppContainer {
    static func makeTaskListViewModel(stack: CoreDataStack = .shared) -> TaskListViewModel {
        let repository = TaskRepository(
            local: TaskLocalDataSource(stack: stack),
            remote: MockTaskRemoteDataSource()
        )
        return TaskListViewModel(repository: repository, network: NetworkMonitor())
    }
}
