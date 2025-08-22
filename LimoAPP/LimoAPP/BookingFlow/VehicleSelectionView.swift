import SwiftUI
import MapKit

struct VehicleSelectionView: View {
    let pickupLocation: CLLocationCoordinate2D
    let destinationLocation: CLLocationCoordinate2D
    
    @State private var selectedVehicle: LuxuryVehicle?
    @State private var showingAmenities = false
    @Environment(\.dismiss) private var dismiss
    
    private let vehicles = LuxuryVehicle.premiumFleet
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 20) {
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "chevron.left")
                                    .font(.title2)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            Spacer()
                            
                            Text("Select Your Vehicle")
                                .font(LuxuryFonts.title2)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Spacer()
                            
                            // Placeholder for alignment
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .opacity(0)
                        }
                        
                        // Journey Info
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Estimated Duration")
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.silver)
                                Text("25-30 minutes")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Distance")
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.silver)
                                Text("15.2 km")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                        }
                        .padding(16)
                        .luxuryCard(variant: .subtle)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Vehicle Selection
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(vehicles) { vehicle in
                                SelectableVehicleCard(
                                    vehicle: vehicle,
                                    isSelected: selectedVehicle?.id == vehicle.id
                                ) {
                                    selectedVehicle = vehicle
                                    LuxuryHaptics.light()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                    
                    // Bottom Action
                    if let vehicle = selectedVehicle {
                        VStack(spacing: 16) {
                            // Price Summary
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Total Estimate")
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.silver)
                                    Text("From \(Int(vehicle.hourlyRate * 0.5)) DKK")
                                        .font(LuxuryFonts.title3)
                                        .foregroundColor(LuxuryColors.gold)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Base Rate")
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.silver)
                                    Text("\(Int(vehicle.hourlyRate)) DKK/hour")
                                        .font(LuxuryFonts.callout)
                                        .foregroundColor(LuxuryColors.platinum)
                                }
                            }
                            .padding(16)
                            .luxuryCard(variant: .prominent)
                            
                            // Continue Button
                            Button(action: { 
                                showingAmenities = true
                                LuxuryHaptics.success()
                            }) {
                                HStack {
                                    Text("Select Amenities")
                                        .font(LuxuryFonts.luxuryButton)
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.title3)
                                }
                            }
                            .luxuryButton(variant: .primary, size: .large)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showingAmenities) {
            if let vehicle = selectedVehicle {
                AmenitiesSelectionView(
                    vehicle: vehicle,
                    pickupLocation: pickupLocation,
                    destinationLocation: destinationLocation
                )
            }
        }
    }
}

// MARK: - Selectable Vehicle Card
struct SelectableVehicleCard: View {
    let vehicle: LuxuryVehicle
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                // Vehicle Image
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LuxuryGradients.glassGradient)
                        .frame(height: 180)
                    
                    Image(systemName: "car.fill")
                        .font(.system(size: 60))
                        .foregroundColor(LuxuryColors.gold)
                    
                    // Selection Indicator
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(LuxuryColors.gold)
                                    .background(
                                        Circle()
                                            .fill(LuxuryColors.deepBlack)
                                            .frame(width: 24, height: 24)
                                    )
                            }
                            Spacer()
                        }
                        .padding(12)
                    }
                }
                
                // Vehicle Details
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vehicle.model)
                                .font(LuxuryFonts.title3)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Text(vehicle.category.rawValue)
                                .font(LuxuryFonts.caption)
                                .foregroundColor(LuxuryColors.gold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(LuxuryColors.gold.opacity(0.2))
                                .cornerRadius(4)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(Int(vehicle.hourlyRate)) DKK/h")
                                .font(LuxuryFonts.callout)
                                .foregroundColor(LuxuryColors.gold)
                            
                            Text("Up to \(vehicle.capacity) passengers")
                                .font(LuxuryFonts.caption)
                                .foregroundColor(LuxuryColors.silver)
                        }
                    }
                    
                    Text(vehicle.description)
                        .font(LuxuryFonts.callout)
                        .foregroundColor(LuxuryColors.silver)
                        .multilineTextAlignment(.leading)
                    
                    // Features
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(vehicle.features, id: \.self) { feature in
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(LuxuryColors.gold)
                                
                                Text(feature)
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.silver)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .luxuryCard(variant: isSelected ? .elevated : .subtle)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? LuxuryColors.gold : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// MARK: - Luxury Vehicle Model
struct LuxuryVehicle: Identifiable {
    let id = UUID()
    let model: String
    let category: VehicleCategory
    let capacity: Int
    let hourlyRate: Double
    let description: String
    let features: [String]
    let imageUrl: String?
    
    enum VehicleCategory: String, CaseIterable {
        case sedan = "Premium Sedan"
        case suv = "Luxury SUV"
        case mpv = "Premium MPV"
    }
    
    static let premiumFleet: [LuxuryVehicle] = [
        LuxuryVehicle(
            model: "Mercedes EQS",
            category: .sedan,
            capacity: 4,
            hourlyRate: 1000,
            description: "Ultimate electric luxury sedan with cutting-edge technology and whisper-quiet performance",
            features: ["Electric", "Massaging Seats", "Premium Sound", "Climate Control"],
            imageUrl: nil
        ),
        LuxuryVehicle(
            model: "Mercedes EQV",
            category: .mpv,
            capacity: 7,
            hourlyRate: 800,
            description: "Spacious electric MPV perfect for larger groups without compromising on luxury",
            features: ["Electric", "7 Seats", "Premium Interior", "WiFi"],
            imageUrl: nil
        ),
        LuxuryVehicle(
            model: "Premium Electric",
            category: .sedan,
            capacity: 4,
            hourlyRate: 800,
            description: "Premium electric vehicles offering sophisticated comfort and environmental consciousness",
            features: ["Electric", "Luxury Interior", "Advanced Safety", "Comfort"],
            imageUrl: nil
        )
    ]
}

#Preview {
    VehicleSelectionView(
        pickupLocation: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683),
        destinationLocation: CLLocationCoordinate2D(latitude: 55.6181, longitude: 12.6561)
    )
}