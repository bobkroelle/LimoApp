import SwiftUI
import Foundation

struct FleetView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FleetViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(LuxuryColors.platinum)
                        }
                        
                        Spacer()
                        
                        Text("Our Premium Fleet")
                            .font(LuxuryFonts.title2)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Spacer()
                        
                        // Placeholder for alignment
                        Image(systemName: "xmark")
                            .font(.title2)
                            .opacity(0)
                    }
                    .padding()
                    
                    // Vehicle List
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: LuxuryColors.gold))
                            .scaleEffect(1.5)
                        Spacer()
                    } else if viewModel.vehicles.isEmpty {
                        Spacer()
                        VStack(spacing: 20) {
                            Image(systemName: "car.2.fill")
                                .font(.system(size: 60))
                                .foregroundColor(LuxuryColors.gold)
                            
                            Text("No Vehicles Available")
                                .font(LuxuryFonts.title2)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Text("Please check back later")
                                .font(LuxuryFonts.body)
                                .foregroundColor(LuxuryColors.silver)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 20) {
                                ForEach(viewModel.vehicles) { vehicle in
                                    FleetVehicleCard(vehicle: vehicle)
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadVehicles()
        }
    }
}


@MainActor
class FleetViewModel: ObservableObject {
    @Published var vehicles: [Vehicle] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadVehicles() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // TODO: Replace with actual Supabase call when client is uncommented
            // let vehicles = try await SupabaseClient.shared.fetchVehicles()
            
            // Mock data based on actual database content
            let mockVehicles = [
                Vehicle(
                    id: "c09b0271-3a11-4ee4-9c28-61fdc683c49a",
                    model: "Mercedes EQS",
                    capacity: 4,
                    licensePlate: "DK-LIMO-03",
                    status: .active,
                    hourlyRate: 1000.00,
                    imageUrl: "/EQS.png",
                    createdAt: Date(),
                    updatedAt: Date()
                ),
                Vehicle(
                    id: "b77dbe04-3cee-47a0-990b-a0aaef5cfc90",
                    model: "Mercedes EQV",
                    capacity: 6,
                    licensePlate: "DK-LIMO-02",
                    status: .active,
                    hourlyRate: 800.00,
                    imageUrl: "/EQV.png",
                    createdAt: Date(),
                    updatedAt: Date()
                ),
                Vehicle(
                    id: "a7b40a91-f9d7-498f-a59f-f47f91208359",
                    model: "Mercedes EQV",
                    capacity: 6,
                    licensePlate: "DK-LIMO-1",
                    status: .active,
                    hourlyRate: 800.00,
                    imageUrl: "/EQV.png",
                    createdAt: Date(),
                    updatedAt: Date()
                ),
                Vehicle(
                    id: "2db1541c-d669-41f7-b5ec-5d94e9faaa65",
                    model: "Mercedes EQV",
                    capacity: 6,
                    licensePlate: "DK-LIMO-04",
                    status: .active,
                    hourlyRate: 800.00,
                    imageUrl: "/EQV.png",
                    createdAt: Date(),
                    updatedAt: Date()
                )
            ]
            
            // Simulate network delay
            try await Task.sleep(nanoseconds: 1_000_000_000)
            
            self.vehicles = mockVehicles
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

struct FleetVehicleCard: View {
    let vehicle: Vehicle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Vehicle Image
            AsyncImage(url: URL(string: "https://qmevraqipmkspaamnafp.supabase.co/storage/v1/object/public/vehicle-images\(vehicle.imageUrl ?? "")")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(LuxuryColors.charcoal)
                    .overlay(
                        Image(systemName: "car.fill")
                            .font(.system(size: 40))
                            .foregroundColor(LuxuryColors.gold)
                    )
            }
            .frame(height: 200)
            .clipped()
            .cornerRadius(12)
            
            // Vehicle Details
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(vehicle.model)
                        .font(LuxuryFonts.title3)
                        .foregroundColor(LuxuryColors.platinum)
                    
                    Spacer()
                    
                    Text("€\(Int(vehicle.hourlyRate))/hr")
                        .font(LuxuryFonts.headline)
                        .foregroundColor(LuxuryColors.gold)
                }
                
                HStack {
                    Label("\(vehicle.capacity) passengers", systemImage: "person.fill")
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                    
                    Spacer()
                    
                    Text(vehicle.licensePlate)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(LuxuryColors.charcoal)
                        .cornerRadius(6)
                }
                
                // Status Badge
                HStack {
                    Circle()
                        .fill(vehicle.status == .active ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    
                    Text(vehicle.status.rawValue.capitalized)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(LuxuryColors.onyx)
        .cornerRadius(16)
    }
}

#Preview {
    FleetView()
}