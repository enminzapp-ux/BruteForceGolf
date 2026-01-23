//
//  LoginView.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//
import SwiftUI
import GoogleSignIn
import GoogleSignInSwift

struct LoginView: View {
    @Binding var userName: String
    @Binding var isLoggedIn: Bool
    @Binding var userEmail: String
    let shotTracker: ShotTracker
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Welcome, \(userName)!")
                .font(.title)
            if !isLoggedIn {
                GoogleSignInButton(scheme: .dark, style: .standard, state: .normal) {
                    performGoogleSignIn()
                }
            } else {
                Button("Sign Out") {
                    GIDSignIn.sharedInstance.signOut()
                    userName = "Guest"
                    isLoggedIn = false
                    userEmail = ""
                }
            }
        }
    }
    
    func performGoogleSignIn() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else { return }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { result, error in
            if let error = error {
                print("🚨 Login failed: \(error.localizedDescription)")
                return
            }
            
            // This extracts the user info after logging in
            guard let user = result?.user else { return }
            
            let name = user.profile?.name ?? "User"
            let email = user.profile?.email ?? ""
            
            // Save to UserDefaults (Learn what this really does)
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            UserDefaults.standard.set(name, forKey: "userName")
            UserDefaults.standard.set(email, forKey: "userEmail")
            
            // Update state
            self.userName = name
            self.isLoggedIn = true
            self.userEmail = email
            
            // Set user in shot tracker
            shotTracker.setUser(email: email)
            
            print("✅ Successfully logged in as \(email)")
        }
    }
}


