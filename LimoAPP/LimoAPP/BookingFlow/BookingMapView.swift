import SwiftUI
import MapKit
import CoreLocation

struct BookingMapView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683), // Copenhagen
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var selectedPickupLocation: CLLocationCoordinate2D?
    @State private var pickupAddress = ""
    @State private var showingDestinationSearch = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Map Background
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: pickupAnnotations) { location in
                    MapPin(coordinate: location.coordinate, tint: LuxuryColors.gold)
                }
                .ignoresSafeArea()
                .onMapCameraChange { mapCameraUpdateContext in
                    // Update region when user pans/zooms
                    region = mapCameraUpdateContext.region
                }
                
                // Center Crosshair for Pickup Selection
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "plus")
                            .font(.title)
                            .foregroundColor(LuxuryColors.gold)
                            .background(
                                Circle()
                                    .fill(LuxuryColors.deepBlack.opacity(0.7))
                                    .frame(width: 40, height: 40)
                            )
                        Spacer()
                    }
                    Spacer()
                }
                .allowsHitTesting(false)
                
                // Luxury Overlay UI
                VStack {
                    // Top Bar
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(LuxuryColors.platinum)
                                .padding(12)
                                .background(LuxuryColors.glassBlack)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Text("Select Pickup Location")
                            .font(LuxuryFonts.title3)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Spacer()
                        
                        Button(action: { centerOnUserLocation() }) {
                            Image(systemName: "location")
                                .font(.title2)
                                .foregroundColor(LuxuryColors.gold)
                                .padding(12)
                                .background(LuxuryColors.glassBlack)
                                .clipShape(Circle())
                        }
                    }
                    .padding()
                    .background(
                        LuxuryGradients.premiumOverlay
                            .ignoresSafeArea(edges: .top)
                    )
                    
                    Spacer()
                    
                    // Bottom Card
                    VStack(spacing: 20) {
                        // Pickup Location Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(LuxuryColors.gold)
                                    .font(.title2)
                                
                                Text("Pickup Location")
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                Spacer()
                            }
                            
                            Text(pickupAddress.isEmpty ? "Tap map to select pickup location" : pickupAddress)
                                .font(LuxuryFonts.body)
                                .foregroundColor(pickupAddress.isEmpty ? LuxuryColors.silver : LuxuryColors.platinum)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(20)
                        .luxuryCard(variant: .prominent)
                        
                        // Continue Button
                        Button(action: { 
                            // Use the center of the current map view as pickup location
                            selectedPickupLocation = region.center
                            reverseGeocode(coordinate: region.center)
                            showingDestinationSearch = true
                            LuxuryHaptics.success()
                        }) {
                            HStack {
                                Text("Use This Location")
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
        .navigationBarHidden(true)
        .onAppear {
            locationManager.requestLocationPermission()
        }
        .onChange(of: locationManager.userLocation) { oldValue, location in
            if let location = location {
                region.center = location.coordinate
            }
        }
        .fullScreenCover(isPresented: $showingDestinationSearch) {
            DestinationSearchView(pickupLocation: selectedPickupLocation ?? region.center)
        }
    }
    
    private var pickupAnnotations: [MapLocation] {
        if let pickup = selectedPickupLocation {
            return [MapLocation(coordinate: pickup, name: "Pickup")]
        }
        return []
    }
    
    private func handleSimpleTap(at point: CGPoint) {
        // For luxury service, use current map center for pickup
        // This ensures consistent, predictable behavior
        let coordinate = region.center
        selectedPickupLocation = coordinate
        
        // Reverse geocode to get address
        reverseGeocode(coordinate: coordinate)
        LuxuryHaptics.light()
    }
    
    private func centerOnUserLocation() {
        if let userLocation = locationManager.userLocation {
            region.center = userLocation.coordinate
            LuxuryHaptics.medium()
        }
    }
    
    private func reverseGeocode(coordinate: CLLocationCoordinate2D) {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            DispatchQueue.main.async {
                if let placemark = placemarks?.first {
                    pickupAddress = formatAddress(from: placemark)
                }
            }
        }
    }
    
    private func formatAddress(from placemark: CLPlacemark) -> String {
        var components: [String] = []
        
        if let streetNumber = placemark.subThoroughfare {
            components.append(streetNumber)
        }
        if let street = placemark.thoroughfare {
            components.append(street)
        }
        if let city = placemark.locality {
            components.append(city)
        }
        
        return components.joined(separator: " ")
    }
}

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        userLocation = locations.last
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
    }
}

// MARK: - Map Location Model
struct MapLocation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let name: String
}

#Preview {
    BookingMapView()
}