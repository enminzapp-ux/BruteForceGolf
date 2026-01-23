//
//  ShotTracker.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/21/26.
//

import Foundation
import FirebaseFirestore
import Observation

@Observable
class ShotTracker {
    var shots: [Shot] = []
    private let db = Firestore.firestore()
    private var userEmail: String = ""
    
    func setUser(email: String) {
        self.userEmail = email
        loadShots()
    }
    
    // Save a new shot to Firebase
    func saveShot(club: String, distance: Double) {
        guard !userEmail.isEmpty else { return }
        
        let shotData: [String: Any] = [
            "club": club,
            "distance": distance,
            "timestamp": Timestamp(date: Date())
        ]
        
        db.collection("users").document(userEmail).collection("shots").addDocument(data: shotData) { error in
            if let error = error {
                print("Error saving shot: \(error)")
            } else {
                print("Shot saved successfully!")
                self.loadShots() // Refresh the list
            }
        }
    }
    
    // Load all shots from Firebase
    func loadShots() {
        guard !userEmail.isEmpty else { return }
        
        db.collection("users").document(userEmail).collection("shots")
            .order(by: "timestamp", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error loading shots: \(error)")
                    return
                }
                
                self.shots = snapshot?.documents.compactMap { doc in
                    let data = doc.data()
                    guard let club = data["club"] as? String,
                          let distance = data["distance"] as? Double,
                          let timestamp = data["timestamp"] as? Timestamp else {
                        return nil
                    }
                    return Shot(
                        distance: distance,
                        timestamp: timestamp.dateValue(),
                        club: club,
                        firestoreID: doc.documentID
                    )
                } ?? []
            }
    }
    
    // Get shots for a specific club
    func getShots(for club: String) -> [Shot] {
        shots.filter { $0.club == club }
    }
    
    // Calculate average for a club
    func averageDistance(for club: String) -> Int {
        let clubShots = getShots(for: club)
        guard !clubShots.isEmpty else { return 0 }
        let total = clubShots.reduce(0) { $0 + $1.distance }
        return Int(total / Double(clubShots.count))
    }
}
