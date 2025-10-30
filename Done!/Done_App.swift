//
//  Done_App.swift
//  Done!
//
//  Created by Aidan Quach on 10/22/25.
//

import SwiftUI

@main
struct Done_App: App {
    @StateObject private var darkModeManager = DarkModeManager.shared
    
    init() {
        // Configure global appearance
        configureAppearance()
        
        // Initialize notification system
        _ = ReminderManager()
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(darkModeManager)
                .environment(\.isDarkMode, darkModeManager.isDarkMode)
        }
    }
    
    private func configureAppearance() {
        // Navigation bar appearance with custom dark mode support
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        
        // Use colors based on current dark mode state
        if darkModeManager.isDarkMode {
            navAppearance.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.09, alpha: 1.0)
            navAppearance.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
            ]
            navAppearance.largeTitleTextAttributes = [
                .foregroundColor: UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
            ]
        } else {
            navAppearance.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1.0)
            navAppearance.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            ]
            navAppearance.largeTitleTextAttributes = [
                .foregroundColor: UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            ]
        }
        
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }
}
