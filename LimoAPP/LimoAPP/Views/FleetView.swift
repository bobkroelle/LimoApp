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
            // Fetch real vehicle data from Supabase
            let vehicles = try await SupabaseManager.shared.fetchVehicles()
            self.vehicles = vehicles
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
            ZStack {
                Rectangle()
                    .fill(LuxuryColors.charcoal)
                
                if let imageName = getLocalImageName(for: vehicle.imageUrl) {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Image(systemName: "car.fill")
                        .font(.system(size: 40))
                        .foregroundColor(LuxuryColors.gold)
                }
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
                    
                    Text("\(Int(vehicle.hourlyRate)) DKK/hr")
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
    
    private func getLocalImageName(for imagePath: String?) -> String? {
        guard let imagePath = imagePath else { return nil }
        
        // Map database image URLs to local bundle image names
        switch imagePath {
        case "/EQS.png":
            return "EQS"
        case "/EQV.png":
            return "EQV"
        default:
            return nil
        }
    }
}

#Preview {
    FleetView()
}