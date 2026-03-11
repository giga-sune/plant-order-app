//
//  LocationMapView.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-06.
//

import SwiftUI
import MapKit
import CoreLocation

struct LocationMap: View {
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var locationHelper: LocationHelper
    
    var onConfirm: (CLLocationCoordinate2D, String) -> Void = { _, _ in }
    var initialLatitude: Double? = nil
    var initialLongitude: Double? = nil
    var followCurrentLocation: Bool = true
    
    @State private var mapLocation = CLLocationCoordinate2D(latitude: 43.6432, longitude: -79.4352)
    @State private var searchText: String = ""
    @State private var annotationText: String = ""

    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 0) {
                
                // Search and find
                HStack {
                    TextField("Search address", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            //perform fwd geocoding to obtain coordinates for given input
                            self.locationHelper.performFwdGeocoding(address: self.searchText)
                        }
                    
                    Button{
                        //perform fwd geocoding
                         self.locationHelper.performFwdGeocoding(address: self.searchText)
                    }label: {
                        Image(systemName: "magnifyingglass")
                    }
                }
                
                // Map View
                Map(interactionModes: .all) {
                    Annotation("\(self.annotationText)", coordinate: mapLocation) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10).fill(Color.blue)
                            Text("📍").padding(5)
                        }
                    }
                }
                .mapStyle(.hybrid(elevation: .realistic, pointsOfInterest: [.airport, .cafe, .school, .park]))
                .mapControls {
                    MapUserLocationButton()
                }
                .onChange(of: locationHelper.currentLocation) { _, newLocation in
                    guard followCurrentLocation else { return }
                    self.mapLocation = CLLocationCoordinate2D(latitude: newLocation.coordinate.latitude, longitude: newLocation.coordinate.longitude)
                    
                }
                .onChange(of: self.locationHelper.fwdGeoLocation){ _, newLocation in
                    self.mapLocation = CLLocationCoordinate2D(latitude: newLocation.coordinate.latitude, longitude: newLocation.coordinate.longitude)
                    self.annotationText = self.searchText
                    
                }
                .onChange(of: self.locationHelper.reverseGeoAddress){_, newAddress in
                    self.annotationText = newAddress
                }
                // Bottom Control Panel
                VStack(spacing: 15) {
                
                    
                    HStack(spacing: 20) {
                        Button("Cancel") {
                            dismiss()
                        }
                        .font(.headline)
                        .foregroundColor(AppColor.accentGreen)
                        
                        Button("Confirm") {
                            onConfirm(mapLocation, annotationText)
                            dismiss()
                        }
                        .font(.headline)
                        .foregroundColor(AppColor.creamText)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(AppColor.accentGreen)
                        .cornerRadius(10)
                    }
                }
                .padding(.vertical, 20)
                .background(AppColor.cardBackground)
            }
            .navigationTitle("Select Location")
            
        }
        .onAppear {
            if let lat = initialLatitude, let lng = initialLongitude {
                self.mapLocation = CLLocationCoordinate2D(latitude: lat, longitude: lng)
            }
        }
    }
}
