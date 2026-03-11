//
//  LocationHelper.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-06.
//

import Foundation
import CoreLocation
import Combine

final class LocationHelper:  NSObject, CLLocationManagerDelegate, ObservableObject{
    
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation = CLLocation(latitude: 0.0, longitude: 0.0)
    
    private let locationManager: CLLocationManager = CLLocationManager()
    
    private static var shared: LocationHelper?
    
    private let geocoder = CLGeocoder()
    @Published var fwdGeoLocation : CLLocation = CLLocation(latitude: 0.0, longitude: 0.0)
    @Published var reverseGeoAddress : String = "Unknown"
    
    static func getInstance() -> LocationHelper {
        if shared == nil {
            shared = LocationHelper()
        }
        return shared!
    }
    
    
    private override init(){
        super.init()
        
        //associate the CLLocationManagerDelegate with CLLocationManager object
        self.locationManager.delegate = self
        
        self.locationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        self.locationManager.activityType = .other
        self.locationManager.pausesLocationUpdatesAutomatically = true
        
        checkLocationPermissions()
    }
    
   //check permissions
    private func checkLocationPermissions(){
        
        self.authorizationStatus = self.locationManager.authorizationStatus
        
        switch self.authorizationStatus {
        case .notDetermined, .denied:
            print(#function, "Location permission not determined or denied. Requesting now.")
            self.locationManager.requestWhenInUseAuthorization()
        case .restricted:
            print(#function, "Approximate location permitted.")
            self.locationManager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: "App need precise location to show accurate information")
        case .authorizedAlways:
            print(#function, "Always location permitted.")
        case .authorizedWhenInUse:
            print(#function, "When In Use location permitted.")
        case .authorized:
            print(#function, "Location permission granted.")
        @unknown default:
            print(#function, "Location permission unknown")
        }
    }
    
    
    //check if authorization status has changed
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager){
        
        self.authorizationStatus = manager.authorizationStatus
        print(#function, "Location authorization changed : \(self.authorizationStatus) ")
        
        switch self.authorizationStatus {
        case .notDetermined, .denied:
            print(#function, "Location permission not determined or denied. Stopping the location updates")
            self.locationManager.stopUpdatingLocation()
            
        case .restricted, .authorizedAlways, .authorizedWhenInUse, .authorized:
            print(#function, "Starting location updates")
            self.locationManager.startUpdatingLocation()
            
        @unknown default:
            print(#function, "Location permission unknown. Stopping the location updates")
            self.locationManager.stopUpdatingLocation()
        }
    }
    
    
    
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        print(#function, "Location updates received : \(locations)")
        
        //processing the last element (most recent) location from the array
        if locations.last != nil{
            print(#function, "most recent location : \(locations.last!)")
            self.currentLocation = locations.last!
        }else{
            self.currentLocation = locations.first ?? CLLocation(latitude: 43.6782, longitude: -79.4321)
            print(#function, "last known location : \(self.currentLocation) ")
            
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        
        print(#function, "Unable to obtain location updates \(error)")
        self.currentLocation = CLLocation(latitude: 43.6782, longitude: -79.4321)
    }
    
    
    func performFwdGeocoding(address : String) {
        
        guard !address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        //cancel any previous geocoding operations
        self.geocoder.cancelGeocode()
        
        self.geocoder.geocodeAddressString(address, completionHandler: { placemarks, error in
            
            if let error = error {
                print(#function, "Unable to perform forward geocoding : \(error)")
                
                self.fwdGeoLocation = CLLocation(latitude: 0.0, longitude: 0.0)
                return
            }
            
            if let placemarks = placemarks {
                //process the results from placemarks array
                print(#function, "placemarks : \(placemarks)")
                
                //process the first location from array
                if let matchingLocation = placemarks.first?.location{
                    self.fwdGeoLocation = matchingLocation
                    print(#function, "Matching coordinates found for address : \(address) \nCoordinates : \(self.fwdGeoLocation)")
                }else{
                    self.fwdGeoLocation = CLLocation(latitude: 0.0, longitude: 0.0)
                    print(#function, "Matching coordinates NOT found for address : \(address)")
                }
                
                return
            }
            
        })
        
    }
    
    // reverse from coordinate to address 
    func performReverseGeocoding(location : CLLocation){
        //cancel any previous geocoding operations
        self.geocoder.cancelGeocode()
        
        self.geocoder.reverseGeocodeLocation(location, completionHandler: { placemarks, error in
            
            if let error = error {
                print(#function, "Unable to perform reverse geocoding : \(error)")
                
                self.reverseGeoAddress = "NA"
                return
            }
            
            if let placemarks = placemarks {
                //process the results from placemarks array
                print(#function, "placemarks : \(placemarks)")
                
                //process the first location from array
                if let matchingAddress = placemarks.first{
                    
                    let street = matchingAddress.thoroughfare ?? "NA"
                    let city = matchingAddress.locality ?? "NA"
                    let postalCode = matchingAddress.postalCode ?? "NA"
                    let country = matchingAddress.country ?? "NA"
                    let province = matchingAddress.administrativeArea ?? "NA"
                    
                    self.reverseGeoAddress = "\(street).\(city).\(postalCode)\n\(province).\(country)"
                    
                    print(#function, "Matching address found for location : \(location) \nAddress : \(self.reverseGeoAddress)")
                }else{
                    self.reverseGeoAddress = "NA"
                    print(#function, "Matching address NOT found for location : \(location)")
                }
                
                return
            }
            
        })
    }
    
    
    // end of location helper class
}
