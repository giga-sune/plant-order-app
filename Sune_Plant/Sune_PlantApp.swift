//
//  Sune_PlantApp.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-02.
//

import SwiftUI
import FirebaseCore
import Firebase

import FirebaseFirestore




@main
struct Sune_PlantApp: App {
    
    init(){
        FirebaseApp.configure()
    }
    

    var body: some Scene {
        WindowGroup {
            ContentView()       
        }
    }
}
