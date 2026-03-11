//
//  FireDbHelper.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-08.
//

import Foundation
import FirebaseCore
import FirebaseFirestore

enum AddPlantResult {
    case created
    case duplicate
    case failed(String)
}


final class FireDbHelper: ObservableObject {
    @Published var plants: [plantData] = []
    private let db = Firestore.firestore()
    private let COLLECTION_NAME = "plantOrders"
    
    private static var shared: FireDbHelper?
    
    static func getInstance() -> FireDbHelper {
        if shared == nil {
            shared = FireDbHelper()
        }
        return shared!
    }
    
    private init() {}
    
    private func duplicateKey(for plant: plantData) -> String {
        let normalizedName = plant.plantName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedType = String(describing: plant.plantType)
        let normalizedSize = String(describing: plant.plantSize)
        let normalizedQuantity = String(plant.quantity)
        let normalizedAddress = plant.locationAddress.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedLat = String(format: "%.5f", plant.latitude)
        let normalizedLng = String(format: "%.5f", plant.longitude)
        
        return [
            normalizedName,
            normalizedType,
            normalizedSize,
            normalizedQuantity,
            normalizedAddress,
            normalizedLat,
            normalizedLng
        ].joined(separator: "|")
    }

    func addPlant(_ plant: plantData, completion: @escaping (AddPlantResult) -> Void) {
        let key = duplicateKey(for: plant)

        db.collection(COLLECTION_NAME)
            .whereField("duplicateKey", isEqualTo: key)
            .limit(to: 1)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failed(error.localizedDescription))
                    return
                }

                if let documents = snapshot?.documents, !documents.isEmpty {
                    completion(.duplicate)
                    return
                }

                let documentRef = self.db.collection(self.COLLECTION_NAME).document(plant.id.uuidString)

                do {
                    try documentRef.setData(from: plant) { writeError in
                        if let writeError = writeError {
                            completion(.failed(writeError.localizedDescription))
                            return
                        }

                        documentRef.setData(["duplicateKey": key], merge: true) { mergeError in
                            if let mergeError = mergeError {
                                completion(.failed(mergeError.localizedDescription))
                                return
                            }

                            completion(.created)
                        }
                    }
                } catch {
                    completion(.failed(error.localizedDescription))
                }
            }
    }

    func updatePlant(_ plant: plantData) {
        db.collection(COLLECTION_NAME)
            .whereField("id", isEqualTo: plant.id.uuidString)
            .limit(to: 1)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error finding document to update: \(error)")
                    return
                }

                guard let document = snapshot?.documents.first else {
                    print("No matching document found for id: \(plant.id.uuidString)")
                    return
                }

                do {
                    try self.db.collection(self.COLLECTION_NAME)
                        .document(document.documentID)
                        .setData(from: plant, merge: false)
                } catch {
                    print("Error updating document: \(error)")
                }
            }
    }
    
    func startListening() {
        db.collection(COLLECTION_NAME)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else { return }
                let updatedPlants = documents.compactMap { try? $0.data(as: plantData.self) }
                DispatchQueue.main.async {
                    self.plants = updatedPlants
                }
            }
    }
    
    func deletePlant(id: String) {
        db.collection(COLLECTION_NAME).document(id).delete()
    }
}
