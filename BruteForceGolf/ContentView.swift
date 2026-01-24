//
//  ContentView.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//
import SwiftUI

struct ContentView: View {
    @State private var isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
    @State private var userName = UserDefaults.standard.string(forKey: "userName") ?? "Guest"
    @State private var userEmail = UserDefaults.standard.string(forKey: "userEmail") ?? ""
    @State private var shotTracker = ShotTracker()
    
    var body: some View {
        ZStack {
            if isLoggedIn {
                VStack {
                    Text("Brute Force Launch Monitor")
                        .font(.headline)
                    Text("Welcome back, \(userName)")
                    
                    // The Bag view will now automatically see the data from ShotTracker
                    Bag()
        
                    Spacer()
                    
                    Button("Log Out") {
                        // Clear saved login info
                        UserDefaults.standard.set(false, forKey: "isLoggedIn")
                        UserDefaults.standard.set("Guest", forKey: "userName")
                        UserDefaults.standard.set("", forKey: "userEmail")
                        
                        self.userName = "Guest"
                        self.isLoggedIn = false
                        self.userEmail = ""
                    }
                    .padding()
                }
                
            } else {
                // Note: We are keeping the old LoginView for now just to get the app running,
                // even though it doesn't talk to Django yet.
                LoginView(userName: $userName, isLoggedIn: $isLoggedIn, userEmail: $userEmail, shotTracker: shotTracker)
            }
        }
        .environment(shotTracker) // Passes data down to Bag()
    }
}

#Preview {
    ContentView()
}
