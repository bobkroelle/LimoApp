import SwiftUI
import MapKit

struct AmenitiesSelectionView: View {
    let vehicle: LuxuryVehicle
    let pickupLocation: CLLocationCoordinate2D
    let destinationLocation: CLLocationCoordinate2D
    
    @State private var selectedAmenities: Set<UUID> = []
    @State private var specialInstructions = ""
    @State private var showingJourneyPreview = false
    @Environment(\.dismiss) private var dismiss
    
    private let amenitiesByCategory = Dictionary(grouping: LuxuryAmenity.premiumAmenities) { $0.category }
    
    var totalAmenitiesPrice: Double {
        LuxuryAmenity.premiumAmenities
            .filter { selectedAmenities.contains($0.id) }
            .reduce(0) { $0 + $1.price }
    }
    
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
                            
                            Text("Premium Amenities")
                                .font(LuxuryFonts.title2)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Spacer()
                            
                            // Placeholder for alignment
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .opacity(0)
                        }
                        
                        // Vehicle Summary
                        HStack {
                            Image(systemName: "car.fill")
                                .foregroundColor(LuxuryColors.gold)
                                .font(.title3)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(vehicle.model)
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.platinum)
                                Text("Base rate: \(Int(vehicle.hourlyRate)) DKK/hour")
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.silver)
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .luxuryCard(variant: .subtle)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Amenities Categories
                    ScrollView {
                        LazyVStack(spacing: 24) {
                            ForEach(AmenityCategory.allCases, id: \.self) { category in
                                if let amenities = amenitiesByCategory[category], !amenities.isEmpty {
                                    AmenityCategorySection(
                                        category: category,
                                        amenities: amenities,
                                        selectedAmenities: $selectedAmenities
                                    )
                                }
                            }
                            
                            // Special Instructions
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Special Instructions")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                TextField("Any special requests for your journey...", text: $specialInstructions, axis: .vertical)
                                    .font(LuxuryFonts.body)
                                    .foregroundColor(LuxuryColors.platinum)
                                    .padding(16)
                                    .background(LuxuryColors.glassBlack)
                                    .cornerRadius(12)
                                    .lineLimit(3...6)
                            }
                            .padding(.horizontal, 20)
                            
                            // Bottom spacing
                            Color.clear.frame(height: 120)
                        }
                        .padding(.top, 20)
                    }
                }
                
                // Bottom Price Summary & Continue
                VStack {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        // Price Breakdown
                        VStack(spacing: 12) {
                            HStack {
                                Text("Vehicle Service")
                                    .font(LuxuryFonts.body)
                                    .foregroundColor(LuxuryColors.platinum)
                                Spacer()
                                Text("From \(Int(vehicle.hourlyRate * 0.5)) DKK")
                                    .font(LuxuryFonts.body)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            if totalAmenitiesPrice > 0 {
                                HStack {
                                    Text("Premium Amenities")
                                        .font(LuxuryFonts.body)
                                        .foregroundColor(LuxuryColors.platinum)
                                    Spacer()
                                    Text("\(Int(totalAmenitiesPrice)) DKK")
                                        .font(LuxuryFonts.body)
                                        .foregroundColor(LuxuryColors.platinum)
                                }
                            }
                            
                            Divider()
                                .background(LuxuryColors.silver)
                            
                            HStack {
                                Text("Total Estimate")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                Spacer()
                                Text("From \(Int(vehicle.hourlyRate * 0.5 + totalAmenitiesPrice)) DKK")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.gold)
                            }
                        }
                        .padding(20)
                        .luxuryCard(variant: .prominent)
                        
                        // Continue Button
                        Button(action: { 
                            showingJourneyPreview = true
                            LuxuryHaptics.success()
                        }) {
                            HStack {
                                Text("Review Journey")
                                    .font(LuxuryFonts.luxuryButton)
                                
                                Image(systemName: "arrow.right")
                                    .font(.title3)
                            }
                        }
                        .luxuryButton(variant: .primary, size: .large)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                    .background(
                        LuxuryGradients.premiumOverlay
                            .ignoresSafeArea(edges: .bottom)
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showingJourneyPreview) {
            JourneyPreviewView(
                vehicle: vehicle,
                pickupLocation: pickupLocation,
                destinationLocation: destinationLocation,
                selectedAmenities: getSelectedAmenities(),
                specialInstructions: specialInstructions
            )
        }
    }
    
    private func getSelectedAmenities() -> [LuxuryAmenity] {
        return LuxuryAmenity.premiumAmenities.filter { selectedAmenities.contains($0.id) }
    }
}

// MARK: - Amenity Category Section
struct AmenityCategorySection: View {
    let category: AmenityCategory
    let amenities: [LuxuryAmenity]
    @Binding var selectedAmenities: Set<UUID>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(LuxuryColors.gold)
                    .font(.title3)
                
                Text(category.displayName)
                    .font(LuxuryFonts.title3)
                    .foregroundColor(LuxuryColors.platinum)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(amenities) { amenity in
                    AmenityCard(
                        amenity: amenity,
                        isSelected: selectedAmenities.contains(amenity.id)
                    ) {
                        toggleAmenity(amenity)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    private func toggleAmenity(_ amenity: LuxuryAmenity) {
        if selectedAmenities.contains(amenity.id) {
            selectedAmenities.remove(amenity.id)
        } else {
            selectedAmenities.insert(amenity.id)
        }
        LuxuryHaptics.light()
    }
}

// MARK: - Amenity Card
struct AmenityCard: View {
    let amenity: LuxuryAmenity
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: amenity.icon)
                        .foregroundColor(isSelected ? LuxuryColors.deepBlack : LuxuryColors.gold)
                        .font(.title3)
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(LuxuryColors.deepBlack)
                            .font(.title3)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(amenity.name)
                        .font(LuxuryFonts.callout)
                        .foregroundColor(isSelected ? LuxuryColors.deepBlack : LuxuryColors.platinum)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(amenity.description)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(isSelected ? LuxuryColors.charcoal : LuxuryColors.silver)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(2)
                    
                    if amenity.price > 0 {
                        Text("\(Int(amenity.price)) DKK")
                            .font(LuxuryFonts.caption)
                            .foregroundColor(isSelected ? LuxuryColors.darkGold : LuxuryColors.gold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Text("Included")
                            .font(LuxuryFonts.caption)
                            .foregroundColor(isSelected ? LuxuryColors.darkGold : LuxuryColors.gold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(16)
            .background(isSelected ? LuxuryColors.gold : LuxuryColors.glassBlack)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? LuxuryColors.lightGold : LuxuryColors.glassBorder, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    AmenitiesSelectionView(
        vehicle: LuxuryVehicle.premiumFleet[0],
        pickupLocation: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683),
        destinationLocation: CLLocationCoordinate2D(latitude: 55.6181, longitude: 12.6561)
    )
}