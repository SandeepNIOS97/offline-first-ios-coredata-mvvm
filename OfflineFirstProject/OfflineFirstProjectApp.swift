//
//  OfflineFirstProjectApp.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 03/12/26.
//

import SwiftUI

@main
struct OfflineFirstProjectApp: App {
    
    @State private var viewModel = AppContainer.makeTaskListViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
