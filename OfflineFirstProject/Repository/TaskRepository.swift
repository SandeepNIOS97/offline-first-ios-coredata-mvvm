//
//  TaskRepositoryProtocol.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import Foundation
protocol TaskRepositoryProtocol {
    func tasks() throws -> [TaskItem]
    func save(_ item: TaskItem) throws
    func delete(_ item: TaskItem) throws
    func sync () async throws
}

/// Offline-first repository:
/// All reads/writes hit Core Data immediately (works offline).
/// Changes are flagged as pending and pushed to the server when sync () runs.
final class TaskRepository: TaskRepositoryProtocol {
    private let local: TaskLocalDataSourceProtocol
    private let remote: TaskRemoteDataSourceProtocol
    init(local: TaskLocalDataSourceProtocol, remote: TaskRemoteDataSourceProtocol) {
        self.local = local
        self.remote = remote
    }
    func tasks() throws -> [TaskItem] { try local.fetchVisible() }
    
    func save(_ item: TaskItem) throws {
        var copy = item
        copy.updatedAt = . now
        copy.syncStatus = .pendingCreateOrUpdate
        try local.upsert (copy)
    }
    func delete(_ item: TaskItem) throws {
        var copy = item
        copy.updatedAt = .now
        copy.syncStatus = .pendingDelete
        try local.upsert (copy) // soft delete until server confirms
    }
    
    /// Push pending local changes, then pull remote changes (last-write-wins).
    func sync() async throws {
        for item in try local.fetchPending() {
            switch item.syncStatus {
            case .pendingCreateOrUpdate:
                try await remote.upsert (item)
                var synced = item
                synced.syncStatus = . synced
                try local.upsert (synced)
            case .pendingDelete:
                try await remote.delete(id: item.id)
                try local.delete (id: item.id)
            case .synced:
                break
            }
        }
        
        let pendingIDs = Set(try local.fetchPending().map(\.id))
        let localByID = Dictionary(uniqueKeysWithValues: try local.fetchVisible().map{($0.id, $0) })
        for var remoteltem in try await remote.fetchAll() where !pendingIDs.contains(remoteltem.id) {
            if let existing = localByID[remoteltem.id], existing.updatedAt >= remoteltem.updatedAt { continue }
            remoteltem.syncStatus = .synced
            try local.upsert (remoteltem)
        }
    }
}
