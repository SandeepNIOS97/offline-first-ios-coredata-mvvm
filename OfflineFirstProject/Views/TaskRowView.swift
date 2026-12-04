//
//  TaskRowView.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import SwiftUI
struct TaskRowView: View {
    let task: TaskItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image (systemName: task.isCompleted ? "checkmark circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .green: .secondary)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading) {
                Text (task.title).strikethrough(task.isCompleted)
                if !task.notes.isEmpty {
                    Text (task.notes).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if task.syncStatus != .synced {
                Image (systemName: "icloud.slash").foregroundStyle(.orange)
            }
        }
    }
}
