//
//  TaskListViewModel.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class TaskListViewModel {
    private(set) var tasks: [TaskItem] = []
    private(set) var isSyncing = false
    var errorMessage: String?
    let network: NetworkMonitor
    private let repository: TaskRepositoryProtocol
    var isOnline: Bool { network.isConnected }
    var pendingCount: Int { tasks.filter { $0.syncStatus != .synced }.count }
    
    init (repository: TaskRepositoryProtocol,
          network: NetworkMonitor) {
        self.repository = repository
        self.network = network
        network.onReconnect = { [weak self] in
            Task { await self?.sync() }
        }
        load ()
    }
    
    func load() {
        do { tasks = try repository.tasks() }
        catch { errorMessage = error.localizedDescription }
    }
    
    func add(title: String, notes: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        perform { try repository.save(TaskItem(title: trimmed, notes: notes)) }
    }
    
    func toggle(_ task: TaskItem) {
        var updated = task
        updated.isCompleted.toggle()
        perform { try repository.save(updated) }
    }
    
    func delete(at offsets: IndexSet) {
        let items = offsets.map { tasks [$0] }
        perform { try items.forEach(repository.delete) }
    }
    
    func sync() async {
        guard isOnline, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false; load() }
        do { try await repository.sync () }
        catch { errorMessage = "Sync failed: \(error.localizedDescription)" }
    }
    
    private func perform(_ work: () throws -> Void) {
        do {
            try work()
            load ()
            Task { await sync() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
