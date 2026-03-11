//
//  PlantData.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-02.
//

import Foundation

struct plantData: Codable, Identifiable {
    var id: UUID
    var plantName: String
    var plantType: PlantType
    var plantSize: PlantSize
    var quantity: Int
    var locationAddress: String
    var latitude: Double
    var longitude: Double

    init(
        id: UUID = UUID(),
        plantName: String,
        plantType: PlantType,
        plantSize: PlantSize,
        quantity: Int = 1,
        locationAddress: String,
        latitude: Double,
        longitude: Double
    ) {
        self.id = id
        self.plantName = plantName
        self.plantType = plantType
        self.plantSize = plantSize
        self.quantity = quantity
        self.locationAddress = locationAddress
        self.latitude = latitude
        self.longitude = longitude
    }
    
}


enum PlantType : Hashable , Codable {
    
    case Indoor, Outdoor
    
}


enum PlantSize : Hashable , Codable {
    
    case Small, Medium, Large
}
