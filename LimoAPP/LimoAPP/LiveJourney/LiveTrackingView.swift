import SwiftUI
import MapKit
import CoreLocation

struct LiveTrackingView: View {
    let booking: ActiveBooking
    @StateObject private var trackingManager = LiveTrackingManager()
    @State private var region: MKCoordinateRegion
    @State private var showingMessaging = false
    @State private var showingPOIs = false
    @State private var routeOverlay: MKPolyline?
    @Environment(\.dismiss) private var dismiss
    
    init(booking: ActiveBooking) {
        self.booking = booking
        self._region = State(initialValue: MKCoordinateRegion(
            center: booking.pickupLocation,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Live Map with Driver Tracking and Route
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: mapAnnotations) { annotation in
                    MapMarker(coordinate: annotation.coordinate, tint: annotation.type == .driver ? .yellow : (annotation.type == .pickup ? .green : .red))
                }
                .onMapCameraChange { _ in
                    // Handle map camera changes
                }
                .ignoresSafeArea()
                
                // Top Status Bar
                VStack {
                    JourneyStatusBar(
                        status: trackingManager.journeyStatus,
                        chauffeur: booking.chauffeur,
                        eta: trackingManager.estimatedArrival,
                        onDismiss: { dismiss() }
                    )
                    
                    Spacer()
                    
                    // Bottom Control Panel
                    VStack(spacing: 0) {
                        // Quick Stats
                        HStack(spacing: 20) {
                            StatCard(
                                icon: "clock.fill",
                                title: "ETA",
                                value: trackingManager.formattedETA,
                                color: LuxuryColors.gold
                            )
                            
                            StatCard(
                                icon: "location.fill",
                                title: "Distance",
                                value: trackingManager.formattedDistance,
                                color: LuxuryColors.platinum
                            )
                            
                            StatCard(
                                icon: "speedometer",
                                title: "Speed",
                                value: "\(Int(trackingManager.currentSpeed)) km/h",
                                color: LuxuryColors.silver
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Action Buttons
                        HStack(spacing: 16) {
                            // Message Chauffeur
                            Button(action: { 
                                showingMessaging = true
                                LuxuryHaptics.light()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "message.fill")
                                        .font(.title3)
                                    Text("Message")
                                        .font(LuxuryFonts.callout)
                                }
                            }
                            .luxuryButton(variant: .secondary, size: .medium)
                            
                            // Discover POIs
                            Button(action: { 
                                showingPOIs = true
                                LuxuryHaptics.light()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "star.circle.fill")
                                        .font(.title3)
                                    Text("Discover")
                                        .font(LuxuryFonts.callout)
                                }
                            }
                            .luxuryButton(variant: .ghost, size: .medium)
                            
                            // Call Chauffeur
                            Button(action: { 
                                callChauffeur()
                                LuxuryHaptics.medium()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "phone.fill")
                                        .font(.title3)
                                    Text("Call")
                                        .font(LuxuryFonts.callout)
                                }
                            }
                            .luxuryButton(variant: .primary, size: .medium)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(LuxuryGradients.glassGradient)
                            .shadow(color: .black.opacity(0.3), radius: 20, y: -5)
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            trackingManager.startTracking(for: booking)
            centerOnRoute()
        }
        .onDisappear {
            trackingManager.stopTracking()
        }
        .onChange(of: trackingManager.driverLocation) { oldValue, newLocation in
            if let location = newLocation {
                updateMapRegion(with: location)
            }
        }
        .sheet(isPresented: $showingMessaging) {
            MessagingView(booking: booking)
        }
        .sheet(isPresented: $showingPOIs) {
            POIDiscoveryView(route: trackingManager.currentRoute)
        }
    }
    
    private var mapAnnotations: [MapAnnotation] {
        var annotations: [MapAnnotation] = []
        
        // Pickup location
        annotations.append(MapAnnotation(
            coordinate: booking.pickupLocation,
            type: .pickup,
            title: "Pickup"
        ))
        
        // Destination
        annotations.append(MapAnnotation(
            coordinate: booking.destinationLocation,
            type: .destination,
            title: "Destination"
        ))
        
        // Driver location
        if let driverLocation = trackingManager.driverLocation {
            annotations.append(MapAnnotation(
                coordinate: driverLocation,
                type: .driver,
                title: booking.chauffeur.name
            ))
        }
        
        return annotations
    }
    
    
    private func centerOnRoute() {
        let coordinates = [booking.pickupLocation, booking.destinationLocation]
        if let driverLocation = trackingManager.driverLocation {
            let allCoordinates = coordinates + [driverLocation]
            region = calculateBoundingRegion(for: allCoordinates)
        } else {
            region = calculateBoundingRegion(for: coordinates)
        }
    }
    
    private func updateMapRegion(with driverLocation: CLLocationCoordinate2D) {
        let coordinates = [booking.pickupLocation, booking.destinationLocation, driverLocation]
        region = calculateBoundingRegion(for: coordinates)
    }
    
    private func calculateBoundingRegion(for coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        guard !coordinates.isEmpty else { return region }
        
        let latitudes = coordinates.map { $0.latitude }
        let longitudes = coordinates.map { $0.longitude }
        
        let minLat = latitudes.min()!
        let maxLat = latitudes.max()!
        let minLon = longitudes.min()!
        let maxLon = longitudes.max()!
        
        let centerLat = (minLat + maxLat) / 2
        let centerLon = (minLon + maxLon) / 2
        
        let latDelta = (maxLat - minLat) * 1.3 // Add padding
        let lonDelta = (maxLon - minLon) * 1.3 // Add padding
        
        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
            span: MKCoordinateSpan(latitudeDelta: max(latDelta, 0.01), longitudeDelta: max(lonDelta, 0.01))
        )
    }
    
    private func callChauffeur() {
        if let url = URL(string: "tel:\(booking.chauffeur.phone)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Journey Status Bar
struct JourneyStatusBar: View {
    let status: JourneyStatus
    let chauffeur: Chauffeur
    let eta: Date?
    let onDismiss: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onDismiss) {
                Image(systemName: "chevron.down")
                    .font(.title3)
                    .foregroundColor(LuxuryColors.platinum)
                    .padding(8)
                    .background(LuxuryColors.glassBlack)
                    .clipShape(Circle())
            }
            
            VStack(spacing: 4) {
                Text(status.displayTitle)
                    .font(LuxuryFonts.callout)
                    .foregroundColor(LuxuryColors.platinum)
                
                if let eta = eta {
                    Text("Arrives \(eta, formatter: timeFormatter)")
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.gold)
                }
            }
            
            Spacer()
            
            // Chauffeur Info
            HStack(spacing: 8) {
                Circle()
                    .fill(LuxuryColors.gold)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text(String(chauffeur.name.prefix(1)))
                            .font(LuxuryFonts.callout)
                            .foregroundColor(LuxuryColors.deepBlack)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(chauffeur.name)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.platinum)
                    
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundColor(index < Int(chauffeur.rating) ? LuxuryColors.gold : LuxuryColors.silver.opacity(0.3))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            LuxuryGradients.premiumOverlay
                .ignoresSafeArea(edges: .top)
        )
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            
            Text(value)
                .font(LuxuryFonts.callout)
                .foregroundColor(LuxuryColors.platinum)
            
            Text(title)
                .font(LuxuryFonts.caption)
                .foregroundColor(LuxuryColors.silver)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .luxuryCard(variant: .subtle)
    }
}

// MARK: - Annotation View
struct AnnotationView: View {
    let annotation: MapAnnotation
    
    var body: some View {
        Group {
            switch annotation.type {
            case .pickup:
                Circle()
                    .fill(LuxuryColors.gold)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Circle()
                            .stroke(LuxuryColors.deepBlack, lineWidth: 3)
                    )
                    .overlay(
                        Text("P")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(LuxuryColors.deepBlack)
                    )
                
            case .destination:
                Circle()
                    .fill(LuxuryColors.platinum)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Circle()
                            .stroke(LuxuryColors.deepBlack, lineWidth: 3)
                    )
                    .overlay(
                        Text("D")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(LuxuryColors.deepBlack)
                    )
                
            case .driver:
                Image(systemName: "car.fill")
                    .font(.title2)
                    .foregroundColor(LuxuryColors.gold)
                    .background(
                        Circle()
                            .fill(LuxuryColors.deepBlack)
                            .frame(width: 30, height: 30)
                    )
                    .shadow(color: LuxuryColors.gold.opacity(0.5), radius: 8)
            }
        }
    }
}

// MARK: - Map Annotation Model
struct MapAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let type: AnnotationType
    let title: String
    
    enum AnnotationType {
        case pickup, destination, driver
    }
}

// Make CLLocationCoordinate2D equatable for MapKit
extension CLLocationCoordinate2D: @retroactive Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        return lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

// MARK: - Time Formatter
private let timeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter
}()

#Preview {
    LiveTrackingView(
        booking: ActiveBooking.mockBooking
    )
}