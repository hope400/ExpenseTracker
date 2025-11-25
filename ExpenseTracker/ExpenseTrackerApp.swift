//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//
import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
struct ExpenseTrackerApp: App {

    @StateObject var appSettings = AppSettings()

    init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("✅ Firebase initialized successfully.")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appSettings)  
                .preferredColorScheme(appSettings.darkMode ? .dark : .light)
        }
    }
}
