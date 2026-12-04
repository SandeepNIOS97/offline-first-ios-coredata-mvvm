//
//  ContentView.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 03/12/26.
//
import SwiftUI

struct ContentView: View {
    @State var viewModel: TaskListViewModel
    @State private var showingAdd = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Label (viewModel.isOnline ? "Online" : "Offline",
                               systemImage: viewModel.isOnline ? "wifi" : "wifi.slash")
                        .foregroundStyle(viewModel.isOnline ? .green : .orange)
                        Spacer()
                        if viewModel.isSyncing { ProgressView() }
                        else if viewModel.pendingCount > 0 {
                            Text("\(viewModel.pendingCount) pending").font(.caption)
                        }
                    }
                }
                Section("Tasks") {
                    ForEach(viewModel.tasks) { task in
                        TaskRowView(task: task) { viewModel.toggle(task) }
                    }
                    .onDelete (perform: viewModel.delete)
                }
            }
            .navigationTitle ("Offline First")
            .refreshable { await viewModel.sync () }
            .toolbar {
                Button("Add", systemImage: "plus") { showingAdd = true }
            }
            .sheet(isPresented: $showingAdd) {
                AddTaskView { viewModel.add(title: $0, notes: $1) }
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil )){
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text (viewModel.errorMessage ?? "")
            }
        }
    }
}

#Preview {
    ContentView(viewModel: AppContainer.makeTaskListViewModel(stack: .preview))
}
