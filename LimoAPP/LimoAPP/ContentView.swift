//
//  ContentView.swift
//  LimoAPP
//
//  Created by Bo Eriksson on 21/08/2025.
//

import SwiftUI
import MapKit

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var showingBookingFlow = false
    @State private var showingFleetView = false
    @State private var showingMyBookings = false
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                mainAppView
            } else {
                AuthView()
                    .environmentObject(authViewModel)
            }
        }
    }
    
    private var mainAppView: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo Area
                    VStack(spacing: 8) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 60))
                            .foregroundColor(LuxuryColors.gold)
                        
                        Text("LUXURY LIMO")
                            .font(LuxuryFonts.elegantDisplay)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Text("Premium Transportation Service")
                            .font(LuxuryFonts.callout)
                            .foregroundColor(LuxuryColors.silver)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    VStack(spacing: 16) {
                        Button("Book Your Journey") {
                            LuxuryHaptics.light()
                            showingBookingFlow = true
                        }
                        .luxuryButton(variant: .primary, size: .large)
                        
                        Button("View Fleet") {
                            LuxuryHaptics.light()
                            showingFleetView = true
                        }
                        .luxuryButton(variant: .secondary, size: .medium)
                        
                        Button("My Bookings") {
                            LuxuryHaptics.light()
                            showingMyBookings = true
                        }
                        .luxuryButton(variant: .ghost, size: .medium)
                        
                        // Sign Out Button
                        Button("Sign Out") {
                            Task {
                                await authViewModel.signOut()
                            }
                        }
                        .font(LuxuryFonts.caption)
                        .foregroundColor(LuxuryColors.silver)
                        .padding(.top, 20)
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer()
                    
                    // Bottom Features
                    HStack(spacing: 40) {
                        FeatureItem(icon: "clock.fill", title: "24/7 Service")
                        FeatureItem(icon: "star.fill", title: "Premium Fleet")
                        FeatureItem(icon: "shield.fill", title: "Professional")
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .fullScreenCover(isPresented: $showingBookingFlow) {
            BookingMapView()
        }
        .fullScreenCover(isPresented: $showingFleetView) {
            FleetView()
        }
        .fullScreenCover(isPresented: $showingMyBookings) {
            MyBookingsView()
        }
    }
}

struct FeatureItem: View {
    let icon: String
    let title: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(LuxuryColors.gold)
            
            Text(title)
                .font(LuxuryFonts.caption)
                .foregroundColor(LuxuryColors.silver)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    ContentView()
}
