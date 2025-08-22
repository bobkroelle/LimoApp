import Foundation
// TODO: Uncomment after adding Supabase Swift package via Xcode
// import Supabase

// TODO: Uncomment after adding Supabase Swift package via Xcode
/*
class SupabaseClient: ObservableObject {
    static let shared = SupabaseClient()
    
    let client: SupabaseClient
    
    private init() {
        // Supabase configuration matching your Next.js project
        guard let url = URL(string: "https://qmevraqipmkspaamnafp.supabase.co") else {
            fatalError("Invalid Supabase URL")
        }
        
        let key = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFtZXZyYXFpcG1rc3BhYW1uYWZwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQzOTczMDUsImV4cCI6MjA2OTk3MzMwNX0.gKxogSSIF7UipddR1H8-Wcjg0fr0YRx56I5LgbzGwrM"
        
        self.client = SupabaseClient(
            supabaseURL: url,
            supabaseKey: key
        )
    }
    
    // MARK: - Authentication
    func signUp(email: String, password: String) async throws -> AuthResponse {
        return try await client.auth.signUp(email: email, password: password)
    }
    
    func signIn(email: String, password: String) async throws -> AuthResponse {
        return try await client.auth.signIn(email: email, password: password)
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    // MARK: - Bookings
    func createBooking(_ booking: BookingInsert) async throws -> Booking {
        return try await client
            .from("bookings")
            .insert(booking)
            .select()
            .single()
            .execute()
            .value
    }
    
    func fetchUserBookings() async throws -> [Booking] {
        return try await client
            .from("bookings")
            .select()
            .execute()
            .value
    }
    
    // MARK: - Vehicles
    func fetchVehicles() async throws -> [Vehicle] {
        return try await client
            .from("vehicles")
            .select()
            .eq("status", value: "active")
            .execute()
            .value
    }
    
    // MARK: - Extra Services (Amenities)
    func fetchExtraServices() async throws -> [ExtraService] {
        return try await client
            .from("extra_services")
            .select()
            .eq("available", value: true)
            .execute()
            .value
    }
}
*/