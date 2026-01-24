//
//  BruteForceGolfApp.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//

import SwiftUI
import GoogleSignIn
import FirebaseCore

@main
struct BruteForceGolfApp: App {
    @State private var locationManager = LocationManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(LocationManager())
        }
    }
}
