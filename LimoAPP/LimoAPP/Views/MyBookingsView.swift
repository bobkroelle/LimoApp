import SwiftUI

struct MyBookingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(LuxuryColors.platinum)
                        }
                        
                        Spacer()
                        
                        Text("My Bookings")
                            .font(LuxuryFonts.title2)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Spacer()
                        
                        // Placeholder for alignment
                        Image(systemName: "xmark")
                            .font(.title2)
                            .opacity(0)
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Empty State
                    VStack(spacing: 20) {
                        Image(systemName: "calendar")
                            .font(.system(size: 60))
                            .foregroundColor(LuxuryColors.gold)
                        
                        Text("No Bookings Yet")
                            .font(LuxuryFonts.title2)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Text("Your luxury journeys will appear here")
                            .font(LuxuryFonts.body)
                            .foregroundColor(LuxuryColors.silver)
                            .multilineTextAlignment(.center)
                        
                        Button("Book Your First Journey") {
                            dismiss()
                        }
                        .luxuryButton(variant: .primary, size: .medium)
                        .padding(.top, 20)
                    }
                    
                    Spacer()
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    MyBookingsView()
}