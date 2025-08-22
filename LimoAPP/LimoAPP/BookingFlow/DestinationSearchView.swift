import SwiftUI
import MapKit
import CoreLocation

struct DestinationSearchView: View {
    let pickupLocation: CLLocationCoordinate2D
    @State private var searchText = ""
    @State private var searchResults: [MKLocalSearchCompletion] = []
    @State private var selectedDestination: CLLocationCoordinate2D?
    @State private var destinationAddress = ""
    @State private var showingVehicleSelection = false
    @StateObject private var searchCompleter = SearchCompleter()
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
                                Image(systemName: "chevron.left")
                                    .font(.title2)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            Spacer()
                            
                            Text("Where to?")
                                .font(LuxuryFonts.title2)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            Spacer()
                            
                            // Placeholder for alignment
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .opacity(0)
                        }
                        
                        // Journey Summary
                        HStack(spacing: 12) {
                            VStack(spacing: 8) {
                                Circle()
                                    .fill(LuxuryColors.gold)
                                    .frame(width: 12, height: 12)
                                
                                Rectangle()
                                    .fill(LuxuryColors.silver)
                                    .frame(width: 2, height: 30)
                                
                                Circle()
                                    .stroke(LuxuryColors.silver, lineWidth: 2)
                                    .frame(width: 12, height: 12)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Pickup")
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.silver)
                                    Text("Selected location")
                                        .font(LuxuryFonts.body)
                                        .foregroundColor(LuxuryColors.platinum)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Destination")
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.silver)
                                    Text(destinationAddress.isEmpty ? "Select destination" : destinationAddress)
                                        .font(LuxuryFonts.body)
                                        .foregroundColor(destinationAddress.isEmpty ? LuxuryColors.silver : LuxuryColors.platinum)
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .luxuryCard(variant: .subtle)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Search Section
                    VStack(spacing: 16) {
                        // Search Bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(LuxuryColors.silver)
                            
                            TextField("Search destination...", text: $searchText)
                                .font(LuxuryFonts.body)
                                .foregroundColor(LuxuryColors.platinum)
                                .textFieldStyle(PlainTextFieldStyle())
                            
                            if !searchText.isEmpty {
                                Button(action: { 
                                    searchText = ""
                                    searchResults = []
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(LuxuryColors.silver)
                                }
                            }
                        }
                        .padding(16)
                        .luxuryCard(variant: .subtle)
                        
                        // Quick Suggestions
                        if searchText.isEmpty {
                            VStack(spacing: 12) {
                                Text("Popular Destinations")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.silver)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 12) {
                                    ForEach(popularDestinations, id: \.name) { destination in
                                        PopularDestinationCard(destination: destination) {
                                            selectDestination(destination)
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Search Results
                        if !searchResults.isEmpty {
                            VStack(spacing: 8) {
                                Text("Search Results")
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.silver)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                LazyVStack(spacing: 8) {
                                    ForEach(searchResults, id: \.title) { result in
                                        SearchResultRow(result: result) {
                                            selectSearchResult(result)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // Continue Button
                    if selectedDestination != nil {
                        Button(action: { 
                            showingVehicleSelection = true
                            LuxuryHaptics.success()
                        }) {
                            HStack {
                                Text("Select Vehicle")
                                    .font(LuxuryFonts.luxuryButton)
                                
                                Image(systemName: "arrow.right")
                                    .font(.title3)
                            }
                        }
                        .luxuryButton(variant: .primary, size: .large)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onChange(of: searchText) { oldValue, newValue in
            searchCompleter.search(query: newValue)
        }
        .onReceive(searchCompleter.$results) { results in
            searchResults = results
        }
        .fullScreenCover(isPresented: $showingVehicleSelection) {
            VehicleSelectionView(
                pickupLocation: pickupLocation,
                destinationLocation: selectedDestination ?? pickupLocation
            )
        }
    }
    
    private func selectDestination(_ destination: PopularDestination) {
        selectedDestination = destination.coordinate
        destinationAddress = destination.address
        searchText = destination.name
        LuxuryHaptics.light()
    }
    
    private func selectSearchResult(_ result: MKLocalSearchCompletion) {
        // Convert search result to coordinate
        let searchRequest = MKLocalSearch.Request(completion: result)
        let search = MKLocalSearch(request: searchRequest)
        
        search.start { response, error in
            if let mapItem = response?.mapItems.first {
                selectedDestination = mapItem.placemark.coordinate
                destinationAddress = "\(result.title), \(result.subtitle)"
                searchText = result.title
                LuxuryHaptics.light()
            }
        }
    }
}

// MARK: - Popular Destinations
struct PopularDestination {
    let name: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    let icon: String
}

private let popularDestinations = [
    PopularDestination(
        name: "Copenhagen Airport",
        address: "Kastrup Airport",
        coordinate: CLLocationCoordinate2D(latitude: 55.6181, longitude: 12.6561),
        icon: "airplane"
    ),
    PopularDestination(
        name: "Tivoli Gardens",
        address: "Vesterbrogade 3",
        coordinate: CLLocationCoordinate2D(latitude: 55.6736, longitude: 12.5681),
        icon: "star.fill"
    ),
    PopularDestination(
        name: "Nyhavn",
        address: "Historic Harbor",
        coordinate: CLLocationCoordinate2D(latitude: 55.6798, longitude: 12.5912),
        icon: "water.waves"
    ),
    PopularDestination(
        name: "The Royal Palace",
        address: "Amalienborg",
        coordinate: CLLocationCoordinate2D(latitude: 55.6844, longitude: 12.5938),
        icon: "crown.fill"
    )
]

// MARK: - UI Components
struct PopularDestinationCard: View {
    let destination: PopularDestination
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: destination.icon)
                    .font(.title2)
                    .foregroundColor(LuxuryColors.gold)
                
                Text(destination.name)
                    .font(LuxuryFonts.caption)
                    .foregroundColor(LuxuryColors.platinum)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(height: 80)
            .frame(maxWidth: .infinity)
            .luxuryCard(variant: .subtle)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchResultRow: View {
    let result: MKLocalSearchCompletion
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "mappin.circle")
                    .foregroundColor(LuxuryColors.gold)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.title)
                        .font(LuxuryFonts.body)
                        .foregroundColor(LuxuryColors.platinum)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(result.subtitle)
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(LuxuryColors.silver)
                    .font(.caption)
            }
            .padding(12)
            .luxuryCard(variant: .subtle)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Search Completer
class SearchCompleter: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published var results: [MKLocalSearchCompletion] = []
    private let completer = MKLocalSearchCompleter()
    
    override init() {
        super.init()
        completer.delegate = self
        completer.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        )
    }
    
    func search(query: String) {
        completer.queryFragment = query
    }
    
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        results = completer.results
    }
}

#Preview {
    DestinationSearchView(pickupLocation: CLLocationCoordinate2D(latitude: 55.6761, longitude: 12.5683))
}