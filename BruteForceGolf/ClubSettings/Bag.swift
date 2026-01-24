//
//  Bag.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//
import SwiftUI

struct Bag: View {
    @Environment(ShotTracker.self) var shotTracker
    
    // Grid Layout
    let columns = Array(repeating: GridItem(.flexible()), count: 3)
    
    // State for popup
    @State private var isAddingClub = false
    @State private var newClubName = ""
    @State private var newClubType = "DRIVER"
    
    let clubTypes = ["DRIVER", "WOOD", "HYBRID", "IRON", "WEDGE", "PUTTER"]
    
    // MARK: - MAIN BODY
    var body: some View {
        NavigationStack {
            ScrollView {
                gridContent
            }
            .navigationTitle("My Bag")
            .navigationDestination(for: String.self) { clubIdString in
                clubDestination(for: clubIdString)
            }
            .sheet(isPresented: $isAddingClub) {
                addClubPopup
            }
        }
        .onAppear {
            shotTracker.loadData()
        }
    }
    
    // MARK: - Grid Content
    var gridContent: some View {
        LazyVGrid(columns: columns, spacing: 20) {
            clubListView
            addButtonView
        }
        .padding()
    }
    
    // MARK: - Navigation Destination
    @ViewBuilder
    func clubDestination(for clubIdString: String) -> some View {
        if let club = shotTracker.clubs.first(where: { String(describing: $0.id) == clubIdString }) {
            ClubSheetView(club: club)
        } else {
            Text("Club not found")
        }
    }
    
    // MARK: - SUB-VIEW 1: The List of Clubs
    var clubListView: some View {
        ForEach(Array(shotTracker.clubs.enumerated()), id: \.element.id) { index, club in
            clubCard(for: club)
        }
    }
    
    func clubCard(for club: GolfClub) -> some View {
        NavigationLink(value: String(describing: club.id)) {
            VStack {
                Text(club.name)
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(width: 100, height: 100)
            .background(Color.blue)
            .cornerRadius(10)
        }
    }
    
    // MARK: - SUB-VIEW 2: The Add Button
    var addButtonView: some View {
        Button(action: { isAddingClub = true }) {
            VStack {
                Image(systemName: "plus")
                    .font(.largeTitle)
                Text("Add Club")
                    .font(.caption)
            }
            .frame(width: 100, height: 100)
            .background(Color.gray.opacity(0.3))
            .foregroundColor(.blue)
            .cornerRadius(10)
        }
    }
    
    // MARK: - SUB-VIEW 3: The Popup Form
    var addClubPopup: some View {
        VStack(spacing: 20) {
            Text("Add New Club")
                .font(.title2)
                .bold()
            
            TextField("Club Name (e.g. Stealth 2)", text: $newClubName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            Picker("Type", selection: $newClubType) {
                ForEach(clubTypes, id: \.self) { type in
                    Text(type).tag(type)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            
            Button("Save Club") {
                saveNewClub()
            }
            .buttonStyle(.borderedProminent)
            .disabled(newClubName.isEmpty)
            
            Button("Cancel") {
                isAddingClub = false
                resetForm()
            }
            .foregroundColor(.red)
            
            Spacer()
        }
        .padding(.top)
        .presentationDetents([.medium])
    }
    
    // MARK: - Logic
    func saveNewClub() {
        guard !newClubName.isEmpty else { return }
        
        NetworkManager.shared.createClub(name: newClubName, type: newClubType) { success in
            if success {
                shotTracker.loadData()
                isAddingClub = false
                resetForm()
            }
        }
    }
    
    func resetForm() {
        newClubName = ""
        newClubType = "DRIVER"
    }
}
