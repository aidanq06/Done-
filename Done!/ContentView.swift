//
//  ContentView.swift
//  Done!
//
//  Created by Aidan Quach on 10/22/25.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var viewModel = HabitsViewModel()
    @StateObject private var darkModeManager = DarkModeManager.shared
    @State private var selectedTab = 0
    @State private var showOnboarding = false

    init() {
        // Configure appearances immediately
        configureDynamicTabBarAppearance()
        configureDynamicNavigationBarAppearance()
    }

    var body: some View {
        ZStack {
            // Dynamic background based on dark mode
            (darkModeManager.isDarkMode ? Color.appBackgroundDark : Color.appBackground)
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                HabitsView()
                    .environmentObject(viewModel)
                    .environment(\.isDarkMode, darkModeManager.isDarkMode)
                    .tabItem {
                        Label("Habits", systemImage: "circle.grid.3x3.fill")
                    }
                    .tag(0)

                CalendarView(viewModel: viewModel)
                    .environment(\.isDarkMode, darkModeManager.isDarkMode)
                    .tabItem {
                        Label("Calendar", systemImage: "calendar")
                    }
                    .tag(1)
            }
            .accentColor(darkModeManager.isDarkMode ? .appPrimaryDark : .appPrimary)

            if showOnboarding {
                OnboardingView(showOnboarding: $showOnboarding)
                    .environmentObject(darkModeManager)
                    .environment(\.isDarkMode, darkModeManager.isDarkMode)
                    .transition(.opacity)
            }
        }
        .environmentObject(darkModeManager)
        .onAppear {
            checkFirstLaunch()
            configureDynamicTabBarAppearance()
            configureDynamicNavigationBarAppearance()
        }
        .onChange(of: darkModeManager.isDarkMode) { _, newValue in
            // Update appearances when dark mode changes
            configureDynamicTabBarAppearance()
            configureDynamicNavigationBarAppearance()
            // Also update the global navigation appearance
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }
    
    private func configureDynamicTabBarAppearance() {
        // Configure tab bar with Apple-like colors
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()

        if darkModeManager.isDarkMode {
            appearance.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.09, alpha: 1.0)
            UITabBar.appearance().tintColor = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
            UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.65, green: 0.65, blue: 0.67, alpha: 1.0)
        } else {
            appearance.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1.0)
            UITabBar.appearance().tintColor = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.55, green: 0.55, blue: 0.57, alpha: 1.0)
        }

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    private func configureDynamicNavigationBarAppearance() {
        // Configure navigation bar with Apple-like colors
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()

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

        navAppearance.shadowColor = .clear
        navAppearance.shadowImage = UIImage()

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }
    
    private func checkFirstLaunch() {
        let hasLaunchedKey = "has_launched_before"
        let hasLaunched = UserDefaults.standard.bool(forKey: hasLaunchedKey)
        
        if !hasLaunched {
            showOnboarding = true
            UserDefaults.standard.set(true, forKey: hasLaunchedKey)
        }
    }
}

#Preview {
    ContentView()
}
