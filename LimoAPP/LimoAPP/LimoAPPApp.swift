//
//  LimoAPPApp.swift
//  LimoAPP
//
//  Created by Bo Eriksson on 21/08/2025.
//

import SwiftUI
import UserNotifications

@main
struct LimoAPPApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Request notification permissions on app launch
                    Task {
                        await NotificationManager.shared.requestNotificationPermission()
                    }
                }
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        
        // Set notification delegate
        UNUserNotificationCenter.current().delegate = NotificationDelegate()
        
        return true
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Clear badge when app becomes active
        NotificationManager.shared.clearBadge()
    }
}
