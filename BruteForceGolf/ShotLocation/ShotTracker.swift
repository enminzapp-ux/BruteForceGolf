//
//  ShotTracker.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/21/26.
//

import Foundation
import Observation

@Observable
class ShotTracker {
    var shots: [Shot] = []
    var clubs: [GolfClub] = [] // We can now track clubs too!
    
    // We no longer need 'db' or 'userEmail' here because
    // the Django backend handles the database and authentication.
    
    init() {
        // Load data immediately when the app starts
        loadData()
    }
    
    // MARK: - Networking
    
    func loadData() {
        // 1. Fetch Clubs First
        NetworkManager.shared.fetchClubs { [weak self] fetchedClubs in
            if let fetchedClubs = fetchedClubs {
                self?.clubs = fetchedClubs
            }
        }
        
        // 2. Fetch Shots
        NetworkManager.shared.fetchShots { [weak self] fetchedShots in
            if let fetchedShots = fetchedShots {
                self?.shots = fetchedShots
            }
        }
    }
    
    // MARK: - Helper Functions (Preserved for your UI)
    
    // Get shots for a specific club (Using the new Club ID or Name)
    func getShots(for clubId: Int) -> [Shot] {
        return shots.filter { $0.club == clubId }
    }
    
    // Calculate average for a club
    func averageDistance(for clubId: Int) -> Int {
        let clubShots = getShots(for: clubId)
        guard !clubShots.isEmpty else { return 0 }
        
        let total = clubShots.reduce(0) { $0 + $1.distance }
        return Int(total / Double(clubShots.count))
    }
}
