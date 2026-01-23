//
//  Clubs.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//

import SwiftUI

struct Bag: View {
    
    let columns = Array(repeating: GridItem(.flexible()), count: 3)
    @State private var clubs = ["Driver", "3 Wood", "3 Iron", "4 Iron", "5 Iron", "6 Iron", "7 Iron", "8 Iron", "9 Iron", "Pitching Wedge", "52° Wedge", "56° Wedge", "60° Wedge", "Putter"]
    
    @State private var addingClub = false
    @State private var newClubName = ""
    @State private var showDuplicateClubAlert = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns)
                {
                    ForEach(clubs, id: \.self)
                    {club in NavigationLink(value: club)
                        {
                            Text(club)
                                .frame(width: 100, height: 100)
                                .background(Color.blue)
                                .foregroundColor(.white)
                        }
                    }
                }
                Button(action: {addingClub = true}) {
                    VStack {
                        Text("+")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        Text("Add Club")
                    }
                }
                            .sheet(isPresented: $addingClub) {
                                VStack(spacing: 8) {
                                    TextField("Name new club", text: $newClubName)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                    
                                    Button(action: {
                                        
                                        if !newClubName.isEmpty && !clubs.contains(newClubName){
                                            clubs.append(newClubName)
                                            
                                            newClubName = ""
                                            addingClub.toggle()
                                        } else{
                                            showDuplicateClubAlert.toggle()
                                        }
                                    })
                                    {
                                        Text("Add to bag")
                                    }
                                    
                                    .alert("Duplicate Club", isPresented: $showDuplicateClubAlert) {
                                        Button("OK", role: .cancel) { }
                                    } message: {
                                        Text("You already have this club in your bag")
                                    }
                                    
                                    Button(action: {
                                        addingClub.toggle()
                                    })
                                    {
                                        Text("Cancel")
                                    }
                                }
                            }
                
                .navigationTitle("My Bag")
                .navigationDestination(for: String.self) { clubName in
                    ClubSheetView(club: clubName)
                }
            }
        }
        

            }
        }

#Preview {
    Bag()
}
