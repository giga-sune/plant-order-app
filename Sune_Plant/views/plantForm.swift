import SwiftUI
import MapKit

struct PlantForm: View {
    @EnvironmentObject var FireDb: FireDbHelper
    
    @State private var plantName: String = ""
    @State var plantType: PlantType = .Indoor
    @State var plantSize: PlantSize = .Medium
    @State var quantity: Int = 1
    @State private var showMapSheet = false
    @State private var selectedAddress: String = ""
    @State private var selectedLatitude: Double?
    @State private var selectedLongitude: Double?
    @State private var showAlert = false
    @State private var showSuccessAlert = false
    @State private var alertMessage = "Please fill in all required fields."
  
    
    private func savePlant() {
        if plantName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            alertMessage = "Please fill in all required fields."
            showAlert = true
            return
        }
        guard let x = selectedLatitude , let y = selectedLongitude
        else {
            alertMessage = "Please select a location."
            showAlert = true
            return
        }
        let newPlant = plantData (
            plantName: plantName,
            plantType: plantType,
            plantSize: plantSize,
            quantity: quantity,
            locationAddress: selectedAddress,
            latitude: x ,
            longitude: y
        )

        FireDb.addPlant(newPlant) { result in
            DispatchQueue.main.async {
                switch result {
                case .created:
                    plantName = ""
                    plantType = .Indoor
                    plantSize = .Medium
                    quantity = 1
                    selectedAddress = ""
                    selectedLatitude = nil
                    selectedLongitude = nil
                    alertMessage = "This plant order has been created."
                    showSuccessAlert = true
                case .duplicate:
                    alertMessage = "This plant order already exists."
                    showAlert = true
                case .failed(let message):
                    alertMessage = "Unable to save plant. \(message)"
                    showAlert = true
                }
            }
        }
        
    }
    
    

    
    
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Form {
                    Section(header: Text("Plant Details").font(.caption).fontWeight(.bold)) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Name")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            TextField("Enter plant name", text: $plantName)
                                .textFieldStyle(.plain)
                                .keyboardType(.default)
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
                        Button(action: {
                            showMapSheet = true
                        }) {
                            HStack {
                                Image(systemName: "location.fill")
                                    .foregroundColor(AppColor.accentGreen)
                                Text(selectedAddress.isEmpty ? "Add Delivery Location" : selectedAddress)
                                    .font(.body)
                                    .foregroundColor(selectedAddress.isEmpty ? AppColor.secondaryText : AppColor.primaryText)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .foregroundColor(.gray.opacity(0.5))
                            }
                        }
                        .foregroundColor(AppColor.accentGreen)
                    }
                    
                    Section {
                        Color.clear.frame(height: 80)
                    }
                    .listRowBackground(Color.clear)
                }
                .scrollContentBackground(.hidden)
                .background(AppColor.backgroundMint)
                .navigationTitle("Order Plants")
                .sheet(isPresented: $showMapSheet) {
                    LocationMap { coordinate, address in
                        selectedAddress = address
                        selectedLatitude = coordinate.latitude
                        selectedLongitude = coordinate.longitude
                    }
                }
                .alert("Error", isPresented: $showAlert) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(alertMessage)
                }
                .alert("Success", isPresented: $showSuccessAlert) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(alertMessage)
                }
                
                VStack {
                    Button(action: {
                        savePlant()
                    }) {
                        Text("Add To Order List")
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
    }
}

