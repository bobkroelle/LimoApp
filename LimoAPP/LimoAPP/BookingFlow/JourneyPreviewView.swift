import SwiftUI
import MapKit

struct JourneyPreviewView: View {
    let vehicle: LuxuryVehicle
    let pickupLocation: CLLocationCoordinate2D
    let destinationLocation: CLLocationCoordinate2D
    let selectedAmenities: [LuxuryAmenity]
    let specialInstructions: String
    
    @State private var region = MKCoordinateRegion()
    @State private var showingBookingConfirmation = false
    @State private var showingLiveTracking = false
    @State private var confirmedBooking: ActiveBooking?
    @Environment(\.dismiss) private var dismiss
    
    private var totalPrice: Double {
        let basePrice = vehicle.hourlyRate * 0.5 // Estimated 30 minutes
        let amenitiesPrice = selectedAmenities.reduce(0) { $0 + $1.price }
        return basePrice + amenitiesPrice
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
                            
                            Text("Journey Preview")
                                .font(LuxuryFonts.title2)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Spacer()
                            
                            // Placeholder for alignment
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .opacity(0)
                        }
                        
                        // Route Map Preview
                        Map(coordinateRegion: $region, annotationItems: routeAnnotations) { location in
                            MapMarker(coordinate: location.coordinate, tint: location.isPickup ? .yellow : .red)
                        }
                        .frame(height: 200)
                        .cornerRadius(16)
                        .disabled(true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Journey Details
                    ScrollView {
                        VStack(spacing: 20) {
                            // Route Information
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Journey Details")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                VStack(spacing: 12) {
                                    RouteStopView(
                                        icon: "circle.fill",
                                        iconColor: LuxuryColors.gold,
                                        title: "Pickup Location",
                                        subtitle: "Selected location on map",
                                        time: "Now"
                                    )
                                    
                                    RouteStopView(
                                        icon: "circle",
                                        iconColor: LuxuryColors.platinum,
                                        title: "Destination",
                                        subtitle: "Selected destination",
                                        time: "25-30 min"
                                    )
                                }
                            }
                            .padding(20)
                            .luxuryCard(variant: .subtle)
                            
                            // Vehicle Information
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Selected Vehicle")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                HStack(spacing: 16) {
                                    Image(systemName: "car.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(LuxuryColors.gold)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(vehicle.model)
                                            .font(LuxuryFonts.callout)
                                            .foregroundColor(LuxuryColors.platinum)
                                        
                                        Text(vehicle.category.rawValue)
                                            .font(LuxuryFonts.caption)
                                            .foregroundColor(LuxuryColors.gold)
                                        
                                        Text("Up to \(vehicle.capacity) passengers")
                                            .font(LuxuryFonts.caption)
                                            .foregroundColor(LuxuryColors.silver)
                                    }
                                    
                                    Spacer()
                                }
                            }
                            .padding(20)
                            .luxuryCard(variant: .subtle)
                            
                            // Selected Amenities
                            if !selectedAmenities.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Premium Amenities")
                                        .font(LuxuryFonts.title3)
                                        .foregroundColor(LuxuryColors.platinum)
                                    
                                    LazyVGrid(columns: [
                                        GridItem(.flexible()),
                                        GridItem(.flexible())
                                    ], spacing: 12) {
                                        ForEach(selectedAmenities) { amenity in
                                            HStack(spacing: 8) {
                                                Image(systemName: amenity.icon)
                                                    .foregroundColor(LuxuryColors.gold)
                                                    .font(.caption)
                                                
                                                Text(amenity.name)
                                                    .font(LuxuryFonts.caption)
                                                    .foregroundColor(LuxuryColors.platinum)
                                                    .lineLimit(1)
                                                
                                                Spacer()
                                                
                                                if amenity.price > 0 {
                                                    Text("\(Int(amenity.price)) DKK")
                                                        .font(LuxuryFonts.caption)
                                                        .foregroundColor(LuxuryColors.gold)
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(20)
                                .luxuryCard(variant: .subtle)
                            }
                            
                            // Special Instructions
                            if !specialInstructions.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Special Instructions")
                                        .font(LuxuryFonts.title3)
                                        .foregroundColor(LuxuryColors.platinum)
                                    
                                    Text(specialInstructions)
                                        .font(LuxuryFonts.body)
                                        .foregroundColor(LuxuryColors.silver)
                                        .multilineTextAlignment(.leading)
                                }
                                .padding(20)
                                .luxuryCard(variant: .subtle)
                            }
                            
                            // Bottom spacing
                            Color.clear.frame(height: 120)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
                
                // Bottom Price & Confirm
                VStack {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        // Final Price
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Total Journey Cost")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.silver)
                                Text("From \(Int(totalPrice)) DKK")
                                    .font(LuxuryFonts.title2)
                                    .foregroundColor(LuxuryColors.gold)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Estimated Duration")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.silver)
                                Text("25-30 minutes")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                        }
                        .padding(20)
                        .luxuryCard(variant: .prominent)
                        
                        // Confirm Booking Button
                        Button(action: { 
                            confirmBooking()
                            LuxuryHaptics.success()
                        }) {
                            HStack {
                                Text("Confirm Luxury Booking")
                                    .font(LuxuryFonts.luxuryButton)
                                
                                Image(systemName: "checkmark")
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
        .onAppear {
            setupMapRegion()
        }
        .alert("Booking Confirmed", isPresented: $showingBookingConfirmation) {
            Button("Track Journey") {
                showingLiveTracking = true
            }
            Button("Go Home") {
                dismiss()
            }
        } message: {
            Text("Your luxury limousine has been booked! Your chauffeur will arrive shortly.")
        }
        .fullScreenCover(isPresented: $showingLiveTracking) {
            if let booking = confirmedBooking {
                LiveTrackingView(booking: booking)
            }
        }
    }
    
    private var routeAnnotations: [RouteLocation] {
        [
            RouteLocation(coordinate: pickupLocation, isPickup: true),
            RouteLocation(coordinate: destinationLocation, isPickup: false)
        ]
    }
    
    private func confirmBooking() {
        // Create confirmed booking
        let booking = ActiveBooking(
            id: "booking_\(UUID().uuidString.prefix(8))",
            pickupLocation: pickupLocation,
            destinationLocation: destinationLocation,
            pickupAddress: "Selected pickup location",
            destinationAddress: "Selected destination",
            vehicle: vehicle,
            chauffeur: Chauffeur.mockChauffeurs.randomElement()!,
            amenities: selectedAmenities,
            totalPrice: totalPrice,
            bookingTime: Date(),
            scheduledPickupTime: Date().addingTimeInterval(600) // 10 minutes from now
        )
        
        confirmedBooking = booking
        
        // Schedule notifications
        NotificationManager.shared.scheduleJourneyNotification(.driverAssigned, for: booking, delay: 2)
        NotificationManager.shared.scheduleJourneyNotification(.driverEnRoute, for: booking, delay: 120) // 2 minutes
        NotificationManager.shared.scheduleJourneyNotification(.driverArrived, for: booking, delay: 300) // 5 minutes
        
        // Schedule amenity notification if amenities selected
        if !selectedAmenities.isEmpty {
            NotificationManager.shared.scheduleAmenityNotification(for: booking)
        }
        
        showingBookingConfirmation = true
    }
    
    private func setupMapRegion() {
        let centerLat = (pickupLocation.latitude + destinationLocation.latitude) / 2
        let centerLng = (pickupLocation.longitude + destinationLocation.longitude) / 2
        
        let latDelta = abs(pickupLocation.latitude - destinationLocation.latitude) * 1.5
        let lngDelta = abs(pickupLocation.longitude - destinationLocation.longitude) * 1.5
        
        region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLng),
            span: MKCoordinateSpan(latitudeDelta: max(latDelta, 0.01), longitudeDelta: max(lngDelta, 0.01))
        )
    }
}

// MARK: - Route Stop View
struct RouteStopView: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let time: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.title3)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(LuxuryFonts.callout)
                    .foregroundColor(LuxuryColors.platinum)
                
                Text(subtitle)
                    .font(LuxuryFonts.caption)
                    .foregroundColor(LuxuryColors.silver)
            }
            
            Spacer()
            
            Text(time)
                .font(LuxuryFonts.caption)
                .foregroundColor(LuxuryColors.gold)
        }
    }
}

// MARK: - Route Location Model
struct RouteLocation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let isPickup: Bool
}

#Preview {
    JourneyPreviewView(
        vehicle: LuxuryVehicle.premiumFleet[0],
        pickupLocation: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683),
        destinationLocation: CLLocationCoordinate2D(latitude: 55.6181, longitude: 12.6561),
        selectedAmenities: Array(LuxuryAmenity.premiumAmenities.prefix(3)),
        specialInstructions: "Please ensure the vehicle is chilled and champagne is ready upon pickup."
    )
}