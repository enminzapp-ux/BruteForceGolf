//
//  BruteForceGolfApp.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//

import SwiftUI
import GoogleSignIn
@main
struct BruteForceGolfApp: App {
    @State private var locationManager = LocationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(LocationManager())
        }
    }
}
