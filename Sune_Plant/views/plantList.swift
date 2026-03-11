import SwiftUI

enum PlantRoute: Hashable {
    case detail(UUID)
    case edit(UUID)
}

struct plantList: View {
    @EnvironmentObject var FireDb: FireDbHelper
    @State private var showAddPlantForm = false
    @State private var showMap = false
    
    var indoorPlants: [plantData] {
        FireDb.plants.filter { $0.plantType == .Indoor }
    }
    
    var outdoorPlants: [plantData] {
        FireDb.plants.filter { $0.plantType == .Outdoor }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.backgroundMint
                    .ignoresSafeArea()

                List {
                    Section("Indoor") {
                        ForEach(indoorPlants) { plant in
                            NavigationLink(value: PlantRoute.detail(plant.id)) {
                                PlantRow(plantName: plant.plantName)
                            }
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let plant = indoorPlants[index]
                                FireDb.plants.removeAll { $0.id == plant.id }
                                FireDb.deletePlant(id: plant.id.uuidString)
                            }
                        }
                    }

                    Section("Outdoor") {
                        ForEach(outdoorPlants) { plant in
                            NavigationLink(value: PlantRoute.detail(plant.id)) {
                                PlantRow(plantName: plant.plantName)
                            }
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let plant = outdoorPlants[index]
                                FireDb.plants.removeAll { $0.id == plant.id }
                                FireDb.deletePlant(id: plant.id.uuidString)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .background(AppColor.backgroundMint)
            }
            .navigationTitle("Plant Order List")
            .navigationDestination(for: PlantRoute.self) { route in
                switch route {
                case .detail(let id):
                    plantDetail(plantId: id)
                case .edit(let id):
                    plantEdit(plantId: id)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddPlantForm = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(AppColor.accentGreen)
                    }
                }
            }
            .sheet(isPresented: $showAddPlantForm) {
                PlantForm()
            }
        }
    }
}
