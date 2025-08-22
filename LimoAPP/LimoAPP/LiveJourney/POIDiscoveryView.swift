import SwiftUI
import MapKit
import CoreLocation

struct POIDiscoveryView: View {
    let route: [CLLocationCoordinate2D]
    @StateObject private var poiManager = POIManager()
    @State private var selectedCategory: POICategory = .restaurants
    @State private var selectedPOI: LuxuryPOI?
    @State private var showingPOIDetails = false
    @Environment(\.dismiss) private var dismiss
    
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
                                Image(systemName: "xmark")
                                    .font(.title2)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            Spacer()
                            
                            Text("Discover Along Your Route")
                                .font(LuxuryFonts.title3)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Spacer()
                            
                            // Placeholder for alignment
                            Image(systemName: "xmark")
                                .font(.title2)
                                .opacity(0)
                        }
                        
                        // Category Selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(POICategory.allCases, id: \.self) { category in
                                    CategoryButton(
                                        category: category,
                                        isSelected: selectedCategory == category
                                    ) {
                                        selectedCategory = category
                                        poiManager.filterPOIs(by: category)
                                        LuxuryHaptics.light()
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.vertical, 20)
                    .background(
                        LuxuryGradients.premiumOverlay
                            .ignoresSafeArea(edges: .top)
                    )
                    
                    // POI List
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(poiManager.filteredPOIs) { poi in
                                POICard(poi: poi) {
                                    selectedPOI = poi
                                    showingPOIDetails = true
                                    LuxuryHaptics.light()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            poiManager.loadPOIsAlongRoute(route)
        }
        .sheet(isPresented: $showingPOIDetails) {
            if let poi = selectedPOI {
                POIDetailView(poi: poi)
            }
        }
    }
}

// MARK: - Category Button
struct CategoryButton: View {
    let category: POICategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.caption)
                
                Text(category.displayName)
                    .font(LuxuryFonts.caption)
            }
            .foregroundColor(isSelected ? LuxuryColors.deepBlack : LuxuryColors.platinum)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? LuxuryColors.gold : LuxuryColors.glassBlack)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.clear : LuxuryColors.glassBorder, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// MARK: - POI Card
struct POICard: View {
    let poi: LuxuryPOI
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // POI Image/Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LuxuryGradients.glassGradient)
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: poi.category.icon)
                        .font(.system(size: 24))
                        .foregroundColor(LuxuryColors.gold)
                }
                
                // POI Information
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(poi.name)
                            .font(LuxuryFonts.callout)
                            .foregroundColor(LuxuryColors.platinum)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        // Distance Badge
                        Text("\(Int(poi.distanceFromRoute))m away")
                            .font(LuxuryFonts.caption)
                            .foregroundColor(LuxuryColors.gold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(LuxuryColors.gold.opacity(0.2))
                            .cornerRadius(4)
                    }
                    
                    Text(poi.description)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack {
                        // Rating
                        HStack(spacing: 2) {
                            ForEach(0..<5) { index in
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(index < Int(poi.rating) ? LuxuryColors.gold : LuxuryColors.silver.opacity(0.3))
                            }
                            
                            Text(String(format: "%.1f", poi.rating))
                                .font(LuxuryFonts.caption)
                                .foregroundColor(LuxuryColors.silver)
                        }
                        
                        Spacer()
                        
                        // Price Level
                        Text(poi.priceLevel)
                            .font(LuxuryFonts.caption)
                            .foregroundColor(LuxuryColors.gold)
                    }
                    
                    // Special Features
                    if !poi.specialFeatures.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(poi.specialFeatures.prefix(3), id: \.self) { feature in
                                    Text(feature)
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.platinum)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(LuxuryColors.glassBlack)
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }
                }
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(LuxuryColors.silver)
            }
            .padding(16)
            .luxuryCard(variant: .subtle)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - POI Detail View
struct POIDetailView: View {
    let poi: LuxuryPOI
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Image
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(LuxuryGradients.glassGradient)
                                .frame(height: 200)
                            
                            Image(systemName: poi.category.icon)
                                .font(.system(size: 60))
                                .foregroundColor(LuxuryColors.gold)
                        }
                        
                        // POI Details
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(poi.name)
                                    .font(LuxuryFonts.title2)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                Text(poi.address)
                                    .font(LuxuryFonts.body)
                                    .foregroundColor(LuxuryColors.silver)
                            }
                            
                            Text(poi.longDescription)
                                .font(LuxuryFonts.body)
                                .foregroundColor(LuxuryColors.platinum)
                                .multilineTextAlignment(.leading)
                            
                            // Features
                            if !poi.specialFeatures.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Special Features")
                                        .font(LuxuryFonts.callout)
                                        .foregroundColor(LuxuryColors.gold)
                                    
                                    LazyVGrid(columns: [
                                        GridItem(.flexible()),
                                        GridItem(.flexible())
                                    ], spacing: 8) {
                                        ForEach(poi.specialFeatures, id: \.self) { feature in
                                            HStack {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(LuxuryColors.gold)
                                                    .font(.caption)
                                                
                                                Text(feature)
                                                    .font(LuxuryFonts.caption)
                                                    .foregroundColor(LuxuryColors.platinum)
                                                
                                                Spacer()
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Hours & Contact
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Information")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.gold)
                                
                                if let hours = poi.openingHours {
                                    HStack {
                                        Image(systemName: "clock")
                                            .foregroundColor(LuxuryColors.silver)
                                        Text(hours)
                                            .font(LuxuryFonts.caption)
                                            .foregroundColor(LuxuryColors.platinum)
                                    }
                                }
                                
                                if let phone = poi.phoneNumber {
                                    HStack {
                                        Image(systemName: "phone")
                                            .foregroundColor(LuxuryColors.silver)
                                        Text(phone)
                                            .font(LuxuryFonts.caption)
                                            .foregroundColor(LuxuryColors.platinum)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button("Add to Journey Route") {
                                // Add POI to route
                                LuxuryHaptics.success()
                                dismiss()
                            }
                            .luxuryButton(variant: .primary, size: .large)
                            
                            HStack(spacing: 12) {
                                Button("Get Directions") {
                                    openInMaps()
                                }
                                .luxuryButton(variant: .secondary, size: .medium)
                                
                                if poi.phoneNumber != nil {
                                    Button("Call") {
                                        callPOI()
                                    }
                                    .luxuryButton(variant: .ghost, size: .medium)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
                
                // Header Controls
                VStack {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(LuxuryColors.platinum)
                                .padding(8)
                                .background(LuxuryColors.glassBlack)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    Spacer()
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private func openInMaps() {
        let coordinate = poi.coordinate
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = poi.name
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault])
    }
    
    private func callPOI() {
        if let phone = poi.phoneNumber, let url = URL(string: "tel:\(phone)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - POI Manager
class POIManager: ObservableObject {
    @Published var allPOIs: [LuxuryPOI] = []
    @Published var filteredPOIs: [LuxuryPOI] = []
    
    func loadPOIsAlongRoute(_ route: [CLLocationCoordinate2D]) {
        // Simulate loading POIs along route
        allPOIs = LuxuryPOI.copenhagenLuxuryPOIs
        filteredPOIs = allPOIs.filter { $0.category == .restaurants }
    }
    
    func filterPOIs(by category: POICategory) {
        filteredPOIs = allPOIs.filter { $0.category == category }
    }
}

// MARK: - POI Models
enum POICategory: String, CaseIterable {
    case restaurants = "restaurants"
    case shopping = "shopping"
    case attractions = "attractions"
    case hotels = "hotels"
    case culture = "culture"
    
    var displayName: String {
        switch self {
        case .restaurants: return "Dining"
        case .shopping: return "Shopping"
        case .attractions: return "Attractions"
        case .hotels: return "Hotels"
        case .culture: return "Culture"
        }
    }
    
    var icon: String {
        switch self {
        case .restaurants: return "fork.knife"
        case .shopping: return "bag"
        case .attractions: return "star"
        case .hotels: return "bed.double"
        case .culture: return "building.columns"
        }
    }
}

struct LuxuryPOI: Identifiable {
    let id = UUID()
    let name: String
    let category: POICategory
    let coordinate: CLLocationCoordinate2D
    let address: String
    let description: String
    let longDescription: String
    let rating: Double
    let priceLevel: String
    let specialFeatures: [String]
    let openingHours: String?
    let phoneNumber: String?
    let distanceFromRoute: Double
    
    static let copenhagenLuxuryPOIs = [
        // Restaurants
        LuxuryPOI(
            name: "Noma",
            category: .restaurants,
            coordinate: CLLocationCoordinate2D(latitude: 55.6969, longitude: 12.5991),
            address: "Refshalevej 96, København",
            description: "World-renowned restaurant with innovative Nordic cuisine",
            longDescription: "Noma, consistently ranked among the world's best restaurants, offers a revolutionary approach to Nordic cuisine. Chef René Redzepi creates extraordinary dishes using locally foraged ingredients and innovative fermentation techniques.",
            rating: 4.9,
            priceLevel: "💎💎💎💎",
            specialFeatures: ["Michelin Stars", "Tasting Menu", "Wine Pairing", "Reservation Required"],
            openingHours: "17:00 - 24:00",
            phoneNumber: "+45 32 96 32 97",
            distanceFromRoute: 250
        ),
        LuxuryPOI(
            name: "Geranium",
            category: .restaurants,
            coordinate: CLLocationCoordinate2D(latitude: 55.7005, longitude: 12.5736),
            address: "Per Henrik Lings Allé 4, København",
            description: "Three Michelin-starred restaurant with stunning city views",
            longDescription: "Located on the 8th floor of Parken Stadium, Geranium offers an unparalleled dining experience combining exceptional cuisine with breathtaking views of Copenhagen.",
            rating: 4.8,
            priceLevel: "💎💎💎💎",
            specialFeatures: ["3 Michelin Stars", "City Views", "Innovative Cuisine", "Fine Dining"],
            openingHours: "18:00 - 23:00",
            phoneNumber: "+45 69 96 00 20",
            distanceFromRoute: 180
        ),
        
        // Shopping
        LuxuryPOI(
            name: "Strøget",
            category: .shopping,
            coordinate: CLLocationCoordinate2D(latitude: 55.6795, longitude: 12.5713),
            address: "Strøget, København K",
            description: "World's longest pedestrian shopping street",
            longDescription: "Strøget is one of Europe's longest pedestrian streets, featuring luxury boutiques, designer stores, and international brands in a beautiful historic setting.",
            rating: 4.5,
            priceLevel: "💎💎💎",
            specialFeatures: ["Luxury Boutiques", "Pedestrian Street", "Historic Architecture", "International Brands"],
            openingHours: "10:00 - 19:00",
            phoneNumber: nil,
            distanceFromRoute: 100
        ),
        
        // Attractions
        LuxuryPOI(
            name: "Tivoli Gardens",
            category: .attractions,
            coordinate: CLLocationCoordinate2D(latitude: 55.6736, longitude: 12.5681),
            address: "Vesterbrogade 3, København V",
            description: "Historic amusement park in the heart of Copenhagen",
            longDescription: "Tivoli Gardens, opened in 1843, is one of the world's oldest amusement parks. This enchanting venue combines thrilling rides with beautiful gardens, fine dining, and cultural performances.",
            rating: 4.7,
            priceLevel: "💎💎",
            specialFeatures: ["Historic Park", "Fine Dining", "Entertainment", "Gardens"],
            openingHours: "11:00 - 23:00",
            phoneNumber: "+45 33 15 10 01",
            distanceFromRoute: 150
        ),
        
        // Culture
        LuxuryPOI(
            name: "Royal Danish Opera",
            category: .culture,
            coordinate: CLLocationCoordinate2D(latitude: 55.6829, longitude: 12.5957),
            address: "Ekvipagemestervej 10, København K",
            description: "World-class opera house with stunning architecture",
            longDescription: "The Royal Danish Opera House, opened in 2005, is a masterpiece of modern architecture. It hosts world-class opera, ballet, and classical music performances in a spectacular waterfront setting.",
            rating: 4.8,
            priceLevel: "💎💎💎",
            specialFeatures: ["Opera Performances", "Modern Architecture", "Waterfront Location", "World-Class Artists"],
            openingHours: "Varies by performance",
            phoneNumber: "+45 33 69 69 33",
            distanceFromRoute: 200
        )
    ]
}

#Preview {
    POIDiscoveryView(route: [])
}