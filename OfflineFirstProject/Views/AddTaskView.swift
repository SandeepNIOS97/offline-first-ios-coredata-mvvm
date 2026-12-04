//
//  AddTaskView.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import SwiftUI
struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var notes = ""
    
    let onSave: (String, String) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                TextField ("Notes", text: $notes, axis: .vertical)
            }
            .navigationTitle ("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button ("Cancel") { dismiss () } }
                ToolbarItem (placement: .confirmationAction) { Button ("Save") { onSave(title, notes); dismiss () }
                        .disabled(title.trimmingCharacters(in: .whitespaces) .isEmpty)
                    
                }
            }
        }
    }
}
