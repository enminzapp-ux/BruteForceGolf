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
        VStack {
            Text("Brute Force Launch Monitor")
                .font(.title)
            Text("Sign in to start tracking shots ⛳️")
                .padding(.bottom, 30)
            if !isLoggedIn {
                GoogleSignInButton(scheme: .dark, style: .standard, state: .normal) {
                    performGoogleSignIn()
                }
                .frame(width: 200, height: 45)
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
                
                guard let user = result?.user else { return }
                
                // 1. Get the Google ID Token (The Key)
                guard let idToken = user.idToken?.tokenString else {
                    print("❌ No ID Token found!")
                    return
                }
                
                print("found google token, sending to Django...")
                
                // 2. Send it to Django to swap for a backend token
                NetworkManager.shared.login(googleToken: idToken) { success in
                    if success {
                        // 3. If Django says OK, update the UI
                        let name = user.profile?.name ?? "User"
                        let email = user.profile?.email ?? ""
                        
                        UserDefaults.standard.set(true, forKey: "isLoggedIn")
                        UserDefaults.standard.set(name, forKey: "userName")
                        UserDefaults.standard.set(email, forKey: "userEmail")
                        
                        self.userName = name
                        self.isLoggedIn = true
                        self.userEmail = email
                        
                        // 4. Load the user's specific data
                        shotTracker.loadData()
                    } else {
                        print("❌ Django rejected the login. Check server logs.")
                    }
                }
            }
        }
}

