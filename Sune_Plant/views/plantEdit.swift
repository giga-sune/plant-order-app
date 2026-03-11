import SwiftUI

struct plantEdit: View {
    let plantId: UUID
    @EnvironmentObject var FireDb: FireDbHelper
    
    @State private var plantName: String = ""
    @State private var plantType: PlantType = .Indoor
    @State private var plantSize: PlantSize = .Medium
    @State private var quantity: Int = 1
    @State private var location: String = "" // ?
    @State private var showMapSheet = false
    @State private var selectedAddress: String = ""
    @State private var selectedLatitude: Double?
    @State private var selectedLongitude: Double?
    @State private var showAlert = false
    
    var selectedPlant: plantData? {
        FireDb.plants.first { $0.id == plantId }
    }
    
    var body: some View {
  
            ZStack(alignment: .bottom) {
                
                Form {
                    
                    Section(header: Text("Plant Details").font(.caption).fontWeight(.bold)) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Name")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            TextField("Enter plant name", text: $plantName)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(AppColor.cardBackground)
                                .cornerRadius(8)
                        }
                        .padding(.vertical, 10)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Type")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Picker("Plant Type", selection: $plantType) {
                                Text("Indoor").tag(PlantType.Indoor)
                                Text("Outdoor").tag(PlantType.Outdoor)
                            }
                            .pickerStyle(.segmented)
                        }
                        .padding(.vertical, 10)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Size")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Picker("Plant Size", selection: $plantSize) {
                                Text("Small").tag(PlantSize.Small)
                                Text("Medium").tag(PlantSize.Medium)
                                Text("Large").tag(PlantSize.Large)
                            }
                            .pickerStyle(.segmented)
                        }
                        .padding(.vertical, 10)
                    }
                    
                    Section(header: Text("Quantity").font(.caption).fontWeight(.bold)) {
                        Stepper(value: $quantity, in: 1...10) {
                            HStack {
                                Text("Items")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text("\(quantity)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppColor.accentGreen)
                            }
                        }
                    }
                    
                    Section(header: Text("Location").font(.caption).fontWeight(.bold)) {
                        
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(AppColor.accentGreen)
                            Text("\(selectedAddress)")
                                .font(.body)
                                .foregroundColor(AppColor.primaryText)
                        }
                        
                    }
                    
                    Section {
                        Button(action: {
                            showMapSheet = true
                        }) {
                            HStack {
                                Text("Edit Delivery Location")
                                    .fontWeight(.semibold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .foregroundColor(.gray.opacity(0.5))
                            }
                            .foregroundColor(AppColor.accentGreen)
                        }
                    }
                    
                    Section {
                        Color.clear.frame(height: 80)
                    }
                    .listRowBackground(Color.clear)
                }
                .scrollContentBackground(.hidden)
                .background(AppColor.backgroundMint)
                .navigationTitle("Edit Plant")
                .sheet(isPresented: $showMapSheet) {
                    LocationMap(
                        onConfirm: { coordinate, address in
                            selectedAddress = address
                            selectedLatitude = coordinate.latitude
                            selectedLongitude = coordinate.longitude
                        },
                        initialLatitude: selectedLatitude,
                        initialLongitude: selectedLongitude,
                        followCurrentLocation: false
                    )
                }
                .alert("Validation Error", isPresented: $showAlert) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("Please fill in all required fields.")
                }
                .onAppear {
                    
                    if let plant = selectedPlant {
                        plantName = plant.plantName
                        plantType = plant.plantType
                        plantSize = plant.plantSize
                        quantity = plant.quantity
                        selectedAddress = plant.locationAddress
                        selectedLatitude = plant.latitude
                        selectedLongitude = plant.longitude
                    }
                    
                }
                
                VStack {
                    Button(action: {
                        
                        updatePlant()
                        
                    }) {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundColor(AppColor.creamText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppColor.accentGreen)
                            .cornerRadius(15)
                            .shadow(color: AppColor.accentGreen.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [AppColor.backgroundMint.opacity(0), AppColor.backgroundMint]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
                )
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
       
    }
    
    
    private func updatePlant() {
        if plantName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            showAlert = true
            return
        }
        guard let x = selectedLatitude , let y = selectedLongitude
        else { return }
        let newPlant = plantData (
            id: plantId,
            plantName: plantName,
            plantType: plantType,
            plantSize: plantSize,
            quantity: quantity,
            locationAddress: selectedAddress,
            latitude: x ,
            longitude: y
        )
        
        FireDb.updatePlant(newPlant)
        
       
    }

    
    
    
    
    
}
//
//#Preview {
//    let vm = PlantViewModel()
//    return plantEdit(plantId: vm.plants.first?.id ?? UUID())
//        .environmentObject(vm)
//}
