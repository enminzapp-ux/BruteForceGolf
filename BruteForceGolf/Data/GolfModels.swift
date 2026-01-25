//
//  GolfModels.swift
//  BruteForceLaunchMonitor
//
//  Created by Jerry Zhang on 1/24/26.
//

import Foundation

struct GolfClub: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let clubType: String // Make sure this matches your Django JSON (e.g. "club_type" or "clubType")
    
    // Helper to decode if your backend sends "club_type" instead of "clubType"
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case clubType = "club_type"
    }
}

struct Shot: Identifiable, Codable, Hashable {
    let id: Int
    let distance: Double
    let club: Int
    let date: String // or let timestamp: String
}
