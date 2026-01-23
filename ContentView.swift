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
                }
                
            } else {
                LoginView(userName: $userName, isLoggedIn: $isLoggedIn, userEmail: $userEmail, shotTracker: shotTracker)
            }
        }
        .environment(shotTracker)
        .onAppear {
            // Restore the user session when app opens
            if isLoggedIn && !userEmail.isEmpty {
                shotTracker.setUser(email: userEmail)
            }
        }
    }
}

#Preview {
    ContentView()
}
