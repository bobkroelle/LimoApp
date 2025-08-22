import Foundation
import UserNotifications
import UIKit
import SwiftUI

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    private init() {}
    
    // MARK: - Permission Management
    func requestNotificationPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            if granted {
                await configureNotificationCategories()
            }
            return granted
        } catch {
            print("Failed to request notification permission: \(error)")
            return false
        }
    }
    
    func checkNotificationPermission() async -> UNAuthorizationStatus {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Notification Categories
    private func configureNotificationCategories() async {
        let center = UNUserNotificationCenter.current()
        
        // Journey Update Actions
        let replyAction = UNTextInputNotificationAction(
            identifier: "REPLY_ACTION",
            title: "Reply to Chauffeur",
            textInputButtonTitle: "Send",
            textInputPlaceholder: "Type your message..."
        )
        
        let callAction = UNNotificationAction(
            identifier: "CALL_ACTION",
            title: "Call Chauffeur",
            options: [.foreground]
        )
        
        let trackAction = UNNotificationAction(
            identifier: "TRACK_ACTION",
            title: "Track Journey",
            options: [.foreground]
        )
        
        // Journey Category
        let journeyCategory = UNNotificationCategory(
            identifier: "JOURNEY_UPDATE",
            actions: [replyAction, callAction, trackAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        // Arrival Category
        let arrivedCategory = UNNotificationCategory(
            identifier: "DRIVER_ARRIVED",
            actions: [callAction, trackAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        await center.setNotificationCategories([journeyCategory, arrivedCategory])
    }
    
    // MARK: - Journey Notifications
    func scheduleJourneyNotification(
        _ type: JourneyNotificationType,
        for booking: ActiveBooking,
        delay: TimeInterval = 0
    ) {
        let content = UNMutableNotificationContent()
        content.title = type.title(for: booking.chauffeur.name)
        content.body = type.body(for: booking)
        content.sound = .default
        content.badge = 1
        
        // Add custom data
        content.userInfo = [
            "bookingId": booking.id,
            "chauffeurName": booking.chauffeur.name,
            "chauffeurPhone": booking.chauffeur.phone,
            "notificationType": type.rawValue
        ]
        
        // Set category for actions
        switch type {
        case .driverAssigned, .driverEnRoute, .journeyStarted:
            content.categoryIdentifier = "JOURNEY_UPDATE"
        case .driverArrived:
            content.categoryIdentifier = "DRIVER_ARRIVED"
        case .journeyCompleted:
            content.categoryIdentifier = "JOURNEY_COMPLETE"
        }
        
        // Create trigger
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(delay, 1), repeats: false)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: "\(booking.id)_\(type.rawValue)",
            content: content,
            trigger: trigger
        )
        
        // Schedule notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }
    
    // MARK: - Luxury Experience Notifications
    func scheduleAmenityNotification(for booking: ActiveBooking) {
        guard !booking.amenities.isEmpty else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Your Luxury Amenities Are Ready"
        
        if booking.amenities.contains(where: { $0.category == .beverages }) {
            content.body = "Your champagne is chilled and ready for pickup. Enjoy your luxury journey!"
        } else {
            content.body = "All requested amenities have been prepared for your journey."
        }
        
        content.sound = .default
        content.userInfo = ["bookingId": booking.id, "type": "amenity_ready"]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 300, repeats: false) // 5 minutes
        let request = UNNotificationRequest(
            identifier: "\(booking.id)_amenities",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule amenity notification: \(error)")
            }
        }
    }
    
    func schedulePOIRecommendation(poi: LuxuryPOI, for booking: ActiveBooking) {
        let content = UNMutableNotificationContent()
        content.title = "Luxury Experience Nearby"
        content.body = "You're passing by \(poi.name) - \(poi.description). Would you like to add it to your route?"
        content.sound = .default
        
        content.userInfo = [
            "bookingId": booking.id,
            "poiName": poi.name,
            "poiCategory": poi.category.rawValue,
            "type": "poi_recommendation"
        ]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        let request = UNNotificationRequest(
            identifier: "\(booking.id)_poi_\(poi.id)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule POI notification: \(error)")
            }
        }
    }
    
    // MARK: - Notification Handling
    func handleNotificationResponse(_ response: UNNotificationResponse) {
        let userInfo = response.notification.request.content.userInfo
        
        switch response.actionIdentifier {
        case "CALL_ACTION":
            if let phone = userInfo["chauffeurPhone"] as? String {
                callChauffeur(phone: phone)
            }
            
        case "REPLY_ACTION":
            if let textResponse = response as? UNTextInputNotificationResponse {
                // Handle text reply - in a full app, this would send to the messaging system
                print("Reply to chauffeur: \(textResponse.userText)")
            }
            
        case "TRACK_ACTION":
            if let bookingId = userInfo["bookingId"] as? String {
                // Open tracking view - in a full app, this would navigate to the tracking screen
                print("Open tracking for booking: \(bookingId)")
            }
            
        default:
            break
        }
    }
    
    private func callChauffeur(phone: String) {
        if let url = URL(string: "tel:\(phone)") {
            DispatchQueue.main.async {
                UIApplication.shared.open(url)
            }
        }
    }
    
    // MARK: - Badge Management
    func updateBadgeCount(_ count: Int) {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }
    
    func clearBadge() {
        updateBadgeCount(0)
    }
}

// MARK: - Notification Types
enum JourneyNotificationType: String, CaseIterable {
    case driverAssigned = "driver_assigned"
    case driverEnRoute = "driver_en_route"
    case driverArrived = "driver_arrived"
    case journeyStarted = "journey_started"
    case journeyCompleted = "journey_completed"
    
    func title(for chauffeurName: String) -> String {
        switch self {
        case .driverAssigned:
            return "Chauffeur Assigned"
        case .driverEnRoute:
            return "\(chauffeurName) is on the way"
        case .driverArrived:
            return "Your chauffeur has arrived"
        case .journeyStarted:
            return "Journey started"
        case .journeyCompleted:
            return "Journey completed"
        }
    }
    
    func body(for booking: ActiveBooking) -> String {
        switch self {
        case .driverAssigned:
            return "\(booking.chauffeur.name) will pick you up in a \(booking.vehicle.model). Track your journey in the app."
        case .driverEnRoute:
            return "Your \(booking.vehicle.model) is heading to your pickup location. Estimated arrival in 5-10 minutes."
        case .driverArrived:
            return "\(booking.chauffeur.name) is waiting at your pickup location in a \(booking.vehicle.model)."
        case .journeyStarted:
            return "Enjoy your luxury journey to \(booking.destinationAddress). Your amenities are ready."
        case .journeyCompleted:
            return "Thank you for choosing our luxury service. We hope you enjoyed your journey!"
        }
    }
}

// MARK: - Notification Delegate
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .badge, .sound])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        NotificationManager.shared.handleNotificationResponse(response)
        completionHandler()
    }
}