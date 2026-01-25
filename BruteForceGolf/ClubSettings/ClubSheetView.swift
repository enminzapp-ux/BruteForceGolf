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
    let club: GolfClub
    
    @Environment(LocationManager.self) var locationManager
    @Environment(ShotTracker.self) var shotTracker
    @State private var startLocation: CLLocation?
    @State private var isTracking = false
    @State private var distance: Double = 0
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    
    // Fetch shots using the ID
    var clubShots: [Shot] {
        shotTracker.getShots(for: club.id)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            mapView
            distanceTrackerView
            shotHistoryView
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
    
    // MARK: - Header
    var headerView: some View {
        VStack {
            Text(club.name)
                .font(.title)
                .bold()
                .padding(.top)
            Text(club.clubType)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Map
    var mapView: some View {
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
    }
    
    // MARK: - Distance Tracker
    var distanceTrackerView: some View {
        VStack {
            Text("\(Int(distance)) Yards")
                .font(.system(size: 50, weight: .black))
            
            trackingButton
        }
        .onChange(of: locationManager.lastLocation) { oldLocation, newLocation in
            updateDistance(newLocation: newLocation)
        }
        .padding()
    }
    
    var trackingButton: some View {
        Button(action: handleTrackingButtonTap) {
            Text(isTracking ? "MARK BALL" : "START SHOT")
                .bold()
                .frame(maxWidth: .infinity)
                .padding()
                .background(isTracking ? .red : .green)
                .foregroundColor(.white)
                .cornerRadius(10)
        }
    }
    
    // MARK: - Shot History
    @ViewBuilder
    var shotHistoryView: some View {
        if !clubShots.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                shotHistoryHeader
                shotHistoryList
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            .padding(.horizontal)
        }
    }
    
    var shotHistoryHeader: some View {
        HStack {
            Text("Shot History")
                .font(.headline)
            Spacer()
            Text("Avg: \(shotTracker.averageDistance(for: club.id)) yds")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    var shotHistoryList: some View {
        ScrollView {
            ForEach(Array(clubShots.enumerated()), id: \.element.id) { index, shot in
                shotRow(index: index, shot: shot)
            }
        }
        .frame(maxHeight: 150)
    }
    
    func shotRow(index: Int, shot: Shot) -> some View {
        HStack {
            Text("Shot \(index + 1)")
            Spacer()
            Text("\(Int(shot.distance)) yards")
                .bold()
            Text(shot.date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Helper Functions
    func handleTrackingButtonTap() {
        if !isTracking {
            startLocation = locationManager.lastLocation
            isTracking = true
            distance = 0
        } else {
            calculateFinalDistance()
            saveShot()
            isTracking = false
            startLocation = nil
        }
    }
    
    func updateDistance(newLocation: CLLocation?) {
        if isTracking, let start = startLocation, let current = newLocation {
            distance = current.distance(from: start) * 1.09361
        }
    }
    
    func calculateFinalDistance() {
        if let start = startLocation, let end = locationManager.lastLocation {
            distance = end.distance(from: start) * 1.09361
        }
    }
    
    func saveShot() {
        NetworkManager.shared.saveShot(clubId: club.id, distance: distance) { success in
            if success {
                print("✅ Shot saved to Django!")
                shotTracker.loadData()
            } else {
                print("❌ Failed to save shot")
            }
        }
    }
}

// Update the Preview to use a fake GolfClub
#Preview {
    ClubSheetView(club: GolfClub(id: 1, name: "Sim Driver", clubType: "DRIVER"))
        .environment(LocationManager())
        .environment(ShotTracker())
}
