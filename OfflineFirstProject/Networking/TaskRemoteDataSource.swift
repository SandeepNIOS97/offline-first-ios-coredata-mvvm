//
//  TaskRemoteDataSource.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import Foundation

protocol TaskRemoteDataSourceProtocol {
    func fetchAll() async throws -> [TaskItem]
    func upsert (_ item: TaskItem) async throws
    func delete (id: UUID) async throws
}

    /// Mock backend simulating latency. Replace with a URLSession-based implementation for a real API.
final class MockTaskRemoteDataSource: TaskRemoteDataSourceProtocol {
    private var storage: [UUID: TaskItem] = [:]
    
    func fetchAll() async throws -> [TaskItem] {
        try await Task.sleep(for: .milliseconds (400))
        return Array (storage.values)
    }
    
    func upsert(_ item: TaskItem) async throws {
        try await Task.sleep(for: .milliseconds (200))
        var copy = item
        copy.syncStatus = .synced
        storage[item.id] = copy
    }
    
    func delete(id: UUID) async throws {
        try await Task.sleep(for: .milliseconds (200))
        storage[id] = nil
    }
}
