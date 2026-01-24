//
//  ClubSheetView.swift
//  BruteForceGolf
//
//  Created by Jerry Zhang on 1/20/26.
//
import SwiftUI
import CoreLocation
import MapKit

struct ClubSheetView: View {
    let club: String
    @Environment(LocationManager.self) var locationManager
    @Environment(ShotTracker.self) var shotTracker
    @State private var startLocation: CLLocation?
    @State private var isTracking = false
    @State private var distance: Double = 0
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    
    var clubShots: [Shot] {
        shotTracker.getShots(for: club)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Text(club)
                .font(.title)
                .bold()
                .padding(.top)
            
            Map(position: $cameraPosition) {
                if let start = startLocation {
                    Marker("Tee", coordinate: start.coordinate)
                        .tint(.green)
                    
                    if let current = locationManager.lastLocation {
                        Marker("Ball", coordinate: current.coordinate)
                            .tint(.blue)
                        
                        MapPolyline(coordinates: [start.coordinate, current.coordinate])
                            .stroke(.white, lineWidth: 3)
                    }
                }
                
                UserAnnotation()
            }
            .mapControls {
                MapScaleView()
                MapUserLocationButton()
            }
            .mapStyle(.standard)
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .padding()
            
            VStack {
                Text("\(Int(distance)) Yards")
                    .font(.system(size: 50, weight: .black))
                
                Button(action: {
                    if !isTracking {
                        startLocation = locationManager.lastLocation
                        isTracking = true
                        distance = 0
                    } else {
                        calculateFinalDistance()
                        shotTracker.saveShot(club: club, distance: distance)
                        isTracking = false
                        startLocation = nil
                    }
                }) {
                    Text(isTracking ? "MARK BALL" : "START SHOT")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isTracking ? .red : .green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .onChange(of: locationManager.lastLocation) { oldLocation, newLocation in
                if isTracking, let start = startLocation, let current = newLocation {
                    distance = current.distance(from: start) * 1.09361
                }
            }
            .padding()
            
            if !clubShots.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Shot History")
                            .font(.headline)
                        Spacer()
                        Text("Avg: \(shotTracker.averageDistance(for: club)) yds")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    ScrollView {
                        ForEach(Array(clubShots.enumerated()), id: \.element.id) { index, shot in
                            HStack {
                                Text("Shot \(index + 1)")
                                Spacer()
                                Text("\(Int(shot.distance)) yards")
                                    .bold()
                                Text(shot.timestamp, style: .time)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .frame(maxHeight: 150)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding(.horizontal)
            }
            
            Spacer()
        }
        .onAppear {
            locationManager.requestPermission()
            locationManager.startUpdating()
        }
        .onDisappear {
            locationManager.stopUpdating()
        }
    }
    
    func calculateFinalDistance() {
        if let start = startLocation, let end = locationManager.lastLocation {
            distance = end.distance(from: start) * 1.09361
        }
    }
}

#Preview {
    ClubSheetView(club: "Driver")
        .environment(LocationManager())
        .environment(ShotTracker())
}
