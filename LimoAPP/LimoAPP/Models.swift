import Foundation
import MapKit

// MARK: - Vehicle
struct Vehicle: Identifiable, Codable {
    let id: String
    let model: String
    let capacity: Int
    let licensePlate: String
    let status: VehicleStatus
    let hourlyRate: Double
    let imageUrl: String?
    let createdAt: Date
    let updatedAt: Date
    
    enum VehicleStatus: String, Codable, CaseIterable {
        case active
        case maintenance
        case inactive
    }
    
    private enum CodingKeys: String, CodingKey {
        case id
        case model
        case capacity
        case licensePlate = "license_plate"
        case status
        case hourlyRate = "hourly_rate"
        case imageUrl = "image_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Chauffeur
struct Chauffeur: Identifiable, Codable {
    let id: String
    let name: String
    let phone: String
    let email: String
    let status: ChauffeurStatus
    let experienceYears: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum ChauffeurStatus: String, Codable, CaseIterable {
        case active
        case inactive
    }
    
    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case phone
        case email
        case status
        case experienceYears = "experience_years"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Booking
struct Booking: Identifiable, Codable {
    let id: String
    let assignmentId: String?
    let customerName: String
    let customerPhone: String
    let customerEmail: String
    let pickupLocation: String
    let destination: String
    let pickupTime: Date
    let extras: [String]
    let totalPrice: Double
    let status: BookingStatus
    let createdAt: Date
    let updatedAt: Date
    
    enum BookingStatus: String, Codable, CaseIterable {
        case pending
        case confirmed
        case inProgress = "in_progress"
        case completed
        case cancelled
    }
    
    private enum CodingKeys: String, CodingKey {
        case id
        case assignmentId = "assignment_id"
        case customerName = "customer_name"
        case customerPhone = "customer_phone"
        case customerEmail = "customer_email"
        case pickupLocation = "pickup_location"
        case destination
        case pickupTime = "pickup_time"
        case extras
        case totalPrice = "total_price"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct BookingInsert: Codable {
    let customerName: String
    let customerPhone: String
    let customerEmail: String
    let pickupLocation: String
    let destination: String
    let pickupTime: Date
    let extras: [String]
    let totalPrice: Double
    
    private enum CodingKeys: String, CodingKey {
        case customerName = "customer_name"
        case customerPhone = "customer_phone"
        case customerEmail = "customer_email"
        case pickupLocation = "pickup_location"
        case destination
        case pickupTime = "pickup_time"
        case extras
        case totalPrice = "total_price"
    }
}

// MARK: - Extra Service (Amenities)
struct ExtraService: Identifiable, Codable {
    let id: String
    let name: String
    let price: Double
    let description: String
    let available: Bool
    let createdAt: Date
    let updatedAt: Date
    
    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case description
        case available
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Luxury Amenity Categories
enum AmenityCategory: String, CaseIterable {
    case beverages
    case climate
    case entertainment
    case comfort
    
    var displayName: String {
        switch self {
        case .beverages: return "Premium Beverages"
        case .climate: return "Climate Control"
        case .entertainment: return "Entertainment"
        case .comfort: return "Comfort Services"
        }
    }
    
    var icon: String {
        switch self {
        case .beverages: return "wineglass"
        case .climate: return "thermometer"
        case .entertainment: return "music.note"
        case .comfort: return "star.fill"
        }
    }
}

struct LuxuryAmenity: Identifiable {
    let id = UUID()
    let name: String
    let price: Double
    let category: AmenityCategory
    let description: String
    let icon: String
    var isSelected: Bool = false
    
    static let premiumAmenities: [LuxuryAmenity] = [
        // Beverages
        LuxuryAmenity(name: "Dom Pérignon", price: 350, category: .beverages, description: "Vintage champagne service", icon: "wineglass"),
        LuxuryAmenity(name: "Krug Grande Cuvée", price: 280, category: .beverages, description: "Premium champagne", icon: "wineglass"),
        LuxuryAmenity(name: "Evian Premium Water", price: 25, category: .beverages, description: "Still mineral water", icon: "drop.fill"),
        LuxuryAmenity(name: "Perrier Champagne", price: 30, category: .beverages, description: "Sparkling mineral water", icon: "drop.triangle.fill"),
        
        // Climate
        LuxuryAmenity(name: "Climate Perfection", price: 0, category: .climate, description: "Custom temperature & humidity", icon: "thermometer"),
        LuxuryAmenity(name: "Ambient Lighting", price: 15, category: .climate, description: "Mood lighting control", icon: "lightbulb.fill"),
        
        // Entertainment
        LuxuryAmenity(name: "Premium Sound", price: 25, category: .entertainment, description: "High-end audio system", icon: "music.note"),
        LuxuryAmenity(name: "Quiet Mode", price: 0, category: .entertainment, description: "Silent journey", icon: "speaker.slash.fill"),
        
        // Comfort
        LuxuryAmenity(name: "Refreshment Towels", price: 20, category: .comfort, description: "Heated luxury towels", icon: "rectangle.fill"),
        LuxuryAmenity(name: "Phone Charging", price: 0, category: .comfort, description: "Wireless device charging", icon: "battery.100")
    ]
}

// MARK: - Location Models
struct LocationData {
    let coordinate: CLLocationCoordinate2D
    let address: String
    let name: String?
}

// MARK: - Journey Data
struct JourneyData {
    let pickup: LocationData
    let destination: LocationData
    let vehicle: Vehicle
    let selectedAmenities: [LuxuryAmenity]
    let estimatedDuration: TimeInterval
    let totalPrice: Double
    let specialInstructions: String?
}