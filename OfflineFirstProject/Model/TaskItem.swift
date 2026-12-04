//
//  TaskItem.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//
import Foundation

/// Sync state of a locally stored record.
enum SyncStatus: Int16, Codable {
    case synced = 0
    case pendingCreateOrUpdate = 1
    case pendingDelete = 2
}

/// Domain model used by ViewModels and Views (decoupled from Core Data).
struct TaskItem: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var notes: String
    var isCompleted: Bool
    var updatedAt: Date
    var syncStatus: SyncStatus
    
    init (id: UUID = UUID(), title: String, notes: String = "", isCompleted: Bool = false, updatedAt: Date = .now, syncStatus: SyncStatus = .pendingCreateOrUpdate) {
        self.id = id
        self.title = title
        self.notes = notes
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
        self.syncStatus = syncStatus
    }
}

