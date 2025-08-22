import Foundation
import CoreLocation
import MapKit
import Combine
import SwiftUI

class LiveTrackingManager: NSObject, ObservableObject {
    @Published var driverLocation: CLLocationCoordinate2D?
    @Published var journeyStatus: JourneyStatus = .driverAssigned
    @Published var estimatedArrival: Date?
    @Published var currentSpeed: Double = 0
    @Published var distanceRemaining: Double = 0
    @Published var currentRoute: [CLLocationCoordinate2D] = []
    @Published var routeCoordinates: [CLLocationCoordinate2D] = []
    
    private var trackingTimer: Timer?
    private var currentBooking: ActiveBooking?
    private var simulatedDriverLocation: CLLocationCoordinate2D?
    
    var formattedETA: String {
        guard let eta = estimatedArrival else { return "--:--" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: eta)
    }
    
    var formattedDistance: String {
        if distanceRemaining < 1000 {
            return "\(Int(distanceRemaining)) m"
        } else {
            return String(format: "%.1f km", distanceRemaining / 1000)
        }
    }
    
    override init() {
        super.init()
    }
    
    func startTracking(for booking: ActiveBooking) {
        currentBooking = booking
        
        // Initialize driver location near pickup
        simulatedDriverLocation = CLLocationCoordinate2D(
            latitude: booking.pickupLocation.latitude + 0.002,
            longitude: booking.pickupLocation.longitude + 0.003
        )
        
        driverLocation = simulatedDriverLocation
        
        // Set initial status based on current time
        journeyStatus = .driverEnRoute
        
        // Calculate initial ETA (simulate 5-10 minutes to pickup)
        estimatedArrival = Date().addingTimeInterval(TimeInterval(Int.random(in: 300...600)))
        
        // Calculate route
        calculateRoute(from: booking.pickupLocation, to: booking.destinationLocation)
        
        // Start location simulation
        startLocationSimulation()
        
        // Simulate journey progression
        startJourneySimulation()
    }
    
    func stopTracking() {
        trackingTimer?.invalidate()
        trackingTimer = nil
    }
    
    private func startLocationSimulation() {
        trackingTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.updateSimulatedLocation()
        }
    }
    
    private func updateSimulatedLocation() {
        guard let booking = currentBooking,
              let currentLocation = simulatedDriverLocation else { return }
        
        // Simulate driver movement based on journey status
        let newLocation: CLLocationCoordinate2D
        
        switch journeyStatus {
        case .driverEnRoute:
            // Move towards pickup location
            newLocation = moveTowards(
                from: currentLocation,
                to: booking.pickupLocation,
                speed: 0.0002
            )
            
            // Check if arrived at pickup
            if distance(from: newLocation, to: booking.pickupLocation) < 50 {
                journeyStatus = .driverArrived
                estimatedArrival = Date().addingTimeInterval(60) // 1 minute to departure
                LuxuryHaptics.success()
            }
            
        case .driverArrived:
            // Stay at pickup location
            newLocation = booking.pickupLocation
            
            // Auto-start journey after 30 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
                if self.journeyStatus == .driverArrived {
                    self.journeyStatus = .journeyInProgress
                    self.estimatedArrival = Date().addingTimeInterval(TimeInterval(Int.random(in: 900...1800)))
                }
            }
            
        case .journeyInProgress:
            // Move towards destination
            newLocation = moveTowards(
                from: currentLocation,
                to: booking.destinationLocation,
                speed: 0.0001
            )
            
            // Update distance and speed
            distanceRemaining = distance(from: newLocation, to: booking.destinationLocation)
            currentSpeed = Double.random(in: 25...60) // Simulate city driving speeds
            
            // Check if arrived at destination
            if distance(from: newLocation, to: booking.destinationLocation) < 50 {
                journeyStatus = .journeyCompleted
                estimatedArrival = nil
                currentSpeed = 0
                LuxuryHaptics.success()
            }
            
        case .journeyCompleted:
            // Stay at destination
            newLocation = booking.destinationLocation
            
        default:
            newLocation = currentLocation
        }
        
        simulatedDriverLocation = newLocation
        driverLocation = newLocation
    }
    
    private func startJourneySimulation() {
        // Simulate journey status changes with realistic timing
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if self.journeyStatus == .driverAssigned {
                self.journeyStatus = .driverEnRoute
                self.estimatedArrival = Date().addingTimeInterval(300) // 5 minutes
            }
        }
    }
    
    // MARK: - Route Calculation
    
    private func calculateRoute(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        request.transportType = .automobile
        
        let directions = MKDirections(request: request)
        directions.calculate { [weak self] response, error in
            DispatchQueue.main.async {
                if let route = response?.routes.first {
                    // Extract coordinates from the route
                    let coordinates = route.polyline.coordinates
                    self?.routeCoordinates = coordinates
                    self?.currentRoute = coordinates
                } else {
                    // Fallback: create a simple straight line route
                    self?.createSimpleRoute(from: start, to: end)
                }
            }
        }
    }
    
    private func createSimpleRoute(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) {
        // Create a simple route with multiple points for better visualization
        let steps = 20
        var coordinates: [CLLocationCoordinate2D] = []
        
        for i in 0...steps {
            let progress = Double(i) / Double(steps)
            let lat = start.latitude + (end.latitude - start.latitude) * progress
            let lon = start.longitude + (end.longitude - start.longitude) * progress
            coordinates.append(CLLocationCoordinate2D(latitude: lat, longitude: lon))
        }
        
        routeCoordinates = coordinates
        currentRoute = coordinates
    }
    
    // MARK: - Helper Functions
    
    private func moveTowards(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D, speed: Double) -> CLLocationCoordinate2D {
        let latDiff = to.latitude - from.latitude
        let lonDiff = to.longitude - from.longitude
        
        let distance = sqrt(latDiff * latDiff + lonDiff * lonDiff)
        
        if distance < speed {
            return to
        }
        
        let ratio = speed / distance
        
        return CLLocationCoordinate2D(
            latitude: from.latitude + (latDiff * ratio),
            longitude: from.longitude + (lonDiff * ratio)
        )
    }
    
    private func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return fromLocation.distance(from: toLocation)
    }
}

// MARK: - Journey Status
enum JourneyStatus: String, CaseIterable {
    case driverAssigned = "driver_assigned"
    case driverEnRoute = "driver_en_route"
    case driverArrived = "driver_arrived"
    case journeyInProgress = "journey_in_progress"
    case journeyCompleted = "journey_completed"
    case journeyCancelled = "journey_cancelled"
    
    var displayTitle: String {
        switch self {
        case .driverAssigned: return "Driver Assigned"
        case .driverEnRoute: return "Driver En Route"
        case .driverArrived: return "Driver Arrived"
        case .journeyInProgress: return "Journey in Progress"
        case .journeyCompleted: return "Journey Completed"
        case .journeyCancelled: return "Journey Cancelled"
        }
    }
    
    var statusColor: Color {
        switch self {
        case .driverAssigned: return LuxuryColors.gold
        case .driverEnRoute: return LuxuryColors.lightGold
        case .driverArrived: return LuxuryColors.success
        case .journeyInProgress: return LuxuryColors.platinum
        case .journeyCompleted: return LuxuryColors.success
        case .journeyCancelled: return LuxuryColors.error
        }
    }
}

// MARK: - Active Booking Model
struct ActiveBooking {
    let id: String
    let pickupLocation: CLLocationCoordinate2D
    let destinationLocation: CLLocationCoordinate2D
    let pickupAddress: String
    let destinationAddress: String
    let vehicle: LuxuryVehicle
    let chauffeur: Chauffeur
    let amenities: [LuxuryAmenity]
    let totalPrice: Double
    let bookingTime: Date
    let scheduledPickupTime: Date
    
    static let mockBooking = ActiveBooking(
        id: "booking_123",
        pickupLocation: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683),
        destinationLocation: CLLocationCoordinate2D(latitude: 55.6181, longitude: 12.6561),
        pickupAddress: "Rådhuspladsen 1, Copenhagen",
        destinationAddress: "Copenhagen Airport, Kastrup",
        vehicle: LuxuryVehicle.premiumFleet[0],
        chauffeur: Chauffeur.mockChauffeurs[0],
        amenities: Array(LuxuryAmenity.premiumAmenities.prefix(3)),
        totalPrice: 1250,
        bookingTime: Date().addingTimeInterval(-3600), // 1 hour ago
        scheduledPickupTime: Date().addingTimeInterval(300) // 5 minutes from now
    )
}

// MARK: - Chauffeur Model Extension
extension Chauffeur {
    static let mockChauffeurs = [
        Chauffeur(
            id: "chauffeur_1",
            name: "Lars Nielsen",
            phone: "+45 12 34 56 78",
            email: "lars@luxurylimo.dk",
            status: .active,
            experienceYears: 15,
            createdAt: Date(),
            updatedAt: Date()
        ),
        Chauffeur(
            id: "chauffeur_2", 
            name: "Maria Andersen",
            phone: "+45 87 65 43 21",
            email: "maria@luxurylimo.dk",
            status: .active,
            experienceYears: 12,
            createdAt: Date(),
            updatedAt: Date()
        )
    ]
    
    var rating: Double { 4.8 }
    var vehicleId: String { "default_vehicle" }
}

// MARK: - MKPolyline Extension
extension MKPolyline {
    var coordinates: [CLLocationCoordinate2D] {
        var coords = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(), count: pointCount)
        getCoordinates(&coords, range: NSRange(location: 0, length: pointCount))
        return coords
    }
}