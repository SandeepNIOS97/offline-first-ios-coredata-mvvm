//
//  TaskLocalDataSource.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import CoreData

protocol TaskLocalDataSourceProtocol {
    func fetchVisible() throws -> [TaskItem]
    func fetchPending() throws -> [TaskItem]
    func upsert(_ item: TaskItem) throws
    func delete (id: UUID) throws
}

/// Core Data backed local store - the single source of truth.
/// Uses the Xcode-generated CDTask class from 'OfflineFirstModel.xcdatamodeld
final class TaskLocalDataSource: TaskLocalDataSourceProtocol {
    private let stack: CoreDataStack
    private var context: NSManagedObjectContext { stack.viewContext }
    init (stack: CoreDataStack) { self.stack = stack }
    
    func fetchVisible() throws -> [TaskItem] {
        try fetch(NSPredicate(format: "syncStatus != %d", SyncStatus.pendingDelete.rawValue))
    }
    
    func fetchPending() throws -> [TaskItem] {
        try fetch(NSPredicate(format: "syncStatus != %d", SyncStatus.synced.rawValue))
    }
    
    func upsert(_ item: TaskItem) throws {
        let object = try find(id: item.id) ?? CDTask(context: context)
        object.id = item.id
        object.title = item.title
        object.notes = item.notes
        object.isCompleted = item.isCompleted
        object.updatedAt = item.updatedAt
        object.syncStatus = item.syncStatus.rawValue
        try stack.savelfNeeded()
    }
    
    func delete (id: UUID) throws {
        if let object = try find(id: id) {
            context.delete (object)
            try stack.savelfNeeded ()
        }
    }
    
    // MARK: - Helpers
    
    private func find(id: UUID) throws -> CDTask? {
        let request = CDTask.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }
    private func fetch(_ predicate: NSPredicate) throws -> [TaskItem] {
        let request = CDTask.fetchRequest()
        request.predicate = predicate
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDTask.updatedAt, ascending: false)]
        return try context.fetch(request).map(Self.map).compactMap { $0 }
    }
    
    private static func map(_ o: CDTask) -> TaskItem? {
        guard let id = o.id else { return nil }
        return TaskItem(id: id,
                        title: o.title ?? "",
                        notes: o.notes ?? "",
                        isCompleted: o.isCompleted, updatedAt: o.updatedAt ?? .now,
                        syncStatus: SyncStatus(rawValue: o.syncStatus) ?? .synced
        )
    }
}
