//
//  Reachability.swift
//  Magic Radio
//
//  Created by BlackFruitApps on 3/7/19.
//  Updated for iOS 15+ using Network framework
//

import Foundation
import Network

public class Reachability {
    private static let monitor = NWPathMonitor()
    private static var isNetworkAvailable = false
    
    static func startMonitoring() {
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
        
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                isNetworkAvailable = path.status == .satisfied
            }
        }
    }
    
    static func stopMonitoring() {
        monitor.cancel()
    }
    
    class func isConnectedToNetwork() -> Bool {
        return isNetworkAvailable
    }
}
