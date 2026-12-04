//
//  NetworkMonitor.swift
//  OfflineFirstProject
//
//  Created by Sandeep Nigam on 04/12/26.
//

import Foundation
import Network
import Observation

/// Publishes connectivity changes using NWPathMonitor.
@Observable
final class NetworkMonitor {
    private(set) var isConnected = true
    var onReconnect: (() -> Void)?
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue (label: "NetworkMonitor")
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            Task { @MainActor in
                guard let self else { return }
                let wasOffline = !self.isConnected
                self.isConnected = connected
                if connected && wasOffline { self.onReconnect?() }
            }
        }
        monitor.start(queue: queue)
    }
    
    deinit { monitor.cancel() }
}
