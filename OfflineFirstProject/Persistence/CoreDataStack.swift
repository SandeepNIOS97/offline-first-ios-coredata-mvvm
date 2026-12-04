//
//  CoreDataStack.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import CoreData

// Owns the Core Data stack. The model is defined in OfflineFirstModel.xcdatamodeld
final class CoreDataStack {
    static let shared = CoreDataStack()
    static let preview = CoreDataStack(inMemory: true)
    static let modelName = "OfflineFirstModel"
    
    /// Loaded once so multiple stacks (shared + preview) don't register duplicate entity classes.
    private static let model: NSManagedObjectModel = {
        guard let url = Bundle.main.url(forResource: modelName, withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: url) else {
            fatalError ("Failed to load Core Data model '\(modelName)'")
            
        }
        return model
    }()
    
    let container: NSPersistentContainer
    var viewContext: NSManagedObjectContext { container.viewContext }
    
    init (inMemory: Bool = false) {
        container = NSPersistentContainer (name: Self.modelName, managedObjectModel: Self.model)
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error { fatalError("Core Data failed to load: \(error)") }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    func savelfNeeded () throws {
        if viewContext.hasChanges { try viewContext.save() }
    }
}
