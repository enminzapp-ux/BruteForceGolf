//
//  Shot.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/21/26.
//

import Foundation

struct Shot: Identifiable {
    
    let id = UUID()
    let distance: Double
    let timestamp: Date
    let club: String
    var firestoreID: String?
    
}
