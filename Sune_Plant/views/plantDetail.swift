import SwiftUI

struct plantDetail: View {
    let plantId: UUID
    @EnvironmentObject var FireDb: FireDbHelper
    @State private var showMapSheet = false
    
    var selectedPlant: plantData? {
        FireDb.plants.first { $0.id == plantId }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.backgroundMint
                .ignoresSafeArea()
            
            if let plant = selectedPlant {
                Form {
                    
                    Section(header: Text("Plant Details").font(.caption).fontWeight(.bold)) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Name")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(AppColor.secondaryText)
                            
                            Text(plant.plantName)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(AppColor.primaryText)
                        }
                        .padding(.vertical, 10)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Type")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(AppColor.secondaryText)
                            
                            Text(plant.plantType == .Indoor ? "Indoor" : "Outdoor")
                                .font(.body)
                                .fontWeight(.medium)
                                .foregroundColor(AppColor.primaryText)
                        }
                        .padding(.vertical, 10)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Plant Size")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(AppColor.secondaryText)
                            
                            Text(plantSizeString(plant.plantSize))
                                .font(.body)
                                .fontWeight(.medium)
                                .foregroundColor(AppColor.primaryText)
                        }
                        .padding(.vertical, 10)
                    }
                    
                    Section(header: Text("Quantity").font(.caption).fontWeight(.bold)) {
                        HStack {
                            Text("Items")
                                .fontWeight(.semibold)
                            Spacer()
                            Text("\(plant.quantity)")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(AppColor.accentGreen)
                        }
                    }
                    
                    Section(header: Text("Location").font(.caption).fontWeight(.bold)) {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(AppColor.accentGreen)
                            Text(plant.locationAddress)
                                .font(.body)
                                .foregroundColor(AppColor.primaryText)
                        }
                    }

                    Section {
                        Button(action: {
                            showMapSheet = true
                        }) {
                            HStack {
                                Image(systemName: "map")
                                    .foregroundColor(AppColor.accentGreen)
                                Text("See on Map")
                                    .foregroundColor(AppColor.accentGreen)
                            }
                        }
                    }
                    
                    Section {
                        Color.clear.frame(height: 80)
                    }
                    .listRowBackground(Color.clear)
                }
                .scrollContentBackground(.hidden)
                .background(AppColor.backgroundMint)
                .sheet(isPresented: $showMapSheet) {
                    LocationMap(
                        initialLatitude: plant.latitude,
                        initialLongitude: plant.longitude,
                        followCurrentLocation: false
                    )
                }
                
                VStack {
                    NavigationLink(value: PlantRoute.edit(plant.id)) {
                        Text("Edit Plant")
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
        
            } else {
                Text("Plant not found")
                    .foregroundColor(AppColor.secondaryText)
            }
        }
        .navigationTitle("Plant Details")
    }
    
    private func plantSizeString(_ size: PlantSize) -> String {
        switch size {
        case .Small: return "Small"
        case .Medium: return "Medium"
        case .Large: return "Large"
        }
    }
}

//#Preview {
//    let vm = PlantViewModel()
//    return plantDetail(plantId: vm.plants.first?.id ?? UUID())
//        .environmentObject(vm)
//}
