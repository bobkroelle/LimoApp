import Foundation
import Supabase

class SupabaseManager: ObservableObject {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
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
    func signUp(email: String, password: String) async throws {
        let _ = try await client.auth.signUp(email: email, password: password)
    }
    
    func signIn(email: String, password: String) async throws {
        let _ = try await client.auth.signIn(email: email, password: password)
    }
    
    func getCurrentUser() async -> Bool {
        return client.auth.currentUser != nil
    }
    
    func listenToAuthChanges() -> AsyncStream<Bool> {
        AsyncStream { continuation in
            Task {
                for await state in client.auth.authStateChanges {
                    continuation.yield(state.session != nil)
                }
            }
        }
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    // MARK: - Vehicles
    func fetchVehicles() async throws -> [Vehicle] {
        let response: [Vehicle] = try await client
            .from("vehicles")
            .select()
            .eq("status", value: "active")
            .execute()
            .value
        return response
    }
}

