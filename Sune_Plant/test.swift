//
//  test.swift
//  Sune_Plant
//
//  Created by Sune Geleta on 2026-03-10.
//

import Foundation
//
//  ContentView.swift
//  CameraLibraryApp
//
//  Created by Jupiter on 2026-03-10.
//

import SwiftUI
import PhotosUI

/*
 
Permissions
 
Privacy - Camera Usage Description
CameraLibraryApp needs to access Camera to click pictures
 
Privacy - Photo Library Usage Description
CameraLibraryApp needs to access Photo Library
 
Privacy - Photo Library Additions Usage Description
CameraLibraryApp needs to access Photo Library to save pictures

*/

struct ContentView: View {
    
    @State private var showSheet: Bool = false
    @State private var permissionGranted: Bool = false
    @State private var showLibraryPicker : Bool = false
    @State private var showCameraPicker : Bool = false
    
    @State private var profileImage: UIImage?
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            ZStack{
                Group {
                    if let image = self.profileImage {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable().scaledToFit()
                            .foregroundStyle(.secondary)
                            .padding(32)
                    }
                }
                .frame(width: 240, height: 240)
                .background(Color(.systemGray6))
                .clipShape(Circle())
                
                Button {
                    self.showSheet.toggle()
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 48, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.blue)
                        .shadow(radius: 1)
                        .padding(8)
                }//Button
                .confirmationDialog("Upload Profile Picture", isPresented: $showSheet){
                    Button{
                        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else{
                            print(#function, "The Photo Library isn't available")
                            return
                        }
                        
                        self.showLibraryPicker = true
                    }label: {
                        Text("Choose photo from Library")
                    }
                    
                    Button{
                        guard UIImagePickerController.isSourceTypeAvailable(.camera) else{
                            print(#function, "Camera isn't available on simulator")
                            return
                        }
                        
                        self.showCameraPicker = true
                    }label: {
                        Text("Take a picture from Camera")
                    }
                }
                
            }//ZStack
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
