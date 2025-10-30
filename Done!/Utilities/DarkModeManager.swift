//
//  DarkModeManager.swift
//  Done!
//
//  Ultra-responsive dark mode management with instant UI updates
//

import SwiftUI
import Combine

@MainActor
class DarkModeManager: ObservableObject {
    static let shared = DarkModeManager()

    // Single source of truth with immediate updates
    @Published private(set) var isDarkMode: Bool {
        didSet {
            // Save to UserDefaults instantly
            UserDefaults.standard.set(isDarkMode, forKey: "dark_mode_enabled")
            // Post notification for immediate UI updates
            NotificationCenter.default.post(name: .darkModeChanged, object: nil)
        }
    }

    // Environment key for dependency injection
    static let darkModeKey = "isDarkMode"

    private init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "dark_mode_enabled")
    }

    // Instant toggle with immediate UI response
    func toggle() {
        withAnimation(.linear(duration: 0.15)) {
            isDarkMode.toggle()
        }
    }

    // Set dark mode instantly without animation
    func setDarkMode(_ isDark: Bool) {
        isDarkMode = isDark
    }

    // Environment value provider
    var environmentValue: Bool {
        isDarkMode
    }
}

// Environment key for SwiftUI dependency injection
private struct DarkModeKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var isDarkMode: Bool {
        get { self[DarkModeKey.self] }
        set { self[DarkModeKey.self] = newValue }
    }
}

// Apple-inspired theme colors
extension Color {
    // MARK: - Background Colors
    static var appBackground: Color {
        Color(red: 0.98, green: 0.98, blue: 0.98) // Light mode - very light gray
    }

    static var appBackgroundDark: Color {
        Color(red: 0.08, green: 0.08, blue: 0.09) // Dark mode - premium dark gray
    }

    static var appSecondaryBackground: Color {
        Color(red: 0.95, green: 0.95, blue: 0.96) // Light mode - light gray
    }

    static var appSecondaryBackgroundDark: Color {
        Color(red: 0.12, green: 0.12, blue: 0.13) // Dark mode - medium gray
    }

    static var appTertiaryBackground: Color {
        Color(red: 0.90, green: 0.90, blue: 0.92) // Light mode - lighter gray
    }

    static var appTertiaryBackgroundDark: Color {
        Color(red: 0.16, green: 0.16, blue: 0.17) // Dark mode - lighter gray
    }

    // MARK: - Text Colors
    static var appPrimary: Color {
        Color(red: 0.0, green: 0.0, blue: 0.0) // Light mode - pure black
    }

    static var appPrimaryDark: Color {
        Color(red: 0.95, green: 0.95, blue: 0.97) // Dark mode - soft white
    }

    static var appSecondary: Color {
        Color(red: 0.55, green: 0.55, blue: 0.57) // Light mode - medium gray
    }

    static var appSecondaryDark: Color {
        Color(red: 0.65, green: 0.65, blue: 0.67) // Dark mode - muted gray
    }

    // MARK: - Button Colors
    static var appPrimaryButtonBackground: Color {
        Color(red: 0.0, green: 0.0, blue: 0.0) // Light mode - black
    }

    static var appPrimaryButtonBackgroundDark: Color {
        Color(red: 0.22, green: 0.22, blue: 0.24) // Dark mode - dark gray
    }

    static var appPrimaryButtonForeground: Color {
        Color(red: 1.0, green: 1.0, blue: 1.0) // Light mode - white
    }

    static var appPrimaryButtonForegroundDark: Color {
        Color(red: 0.95, green: 0.95, blue: 0.97) // Dark mode - soft white
    }

    // MARK: - Border Colors
    static var appBorder: Color {
        Color(red: 0.85, green: 0.85, blue: 0.87) // Light mode - light border
    }

    static var appBorderDark: Color {
        Color(red: 0.25, green: 0.25, blue: 0.27) // Dark mode - subtle border
    }

    // MARK: - Accent Colors (unchanged)
    static var appAccentButtonBackground: Color {
        Color.accentColor
    }

    static var appAccentButtonForeground: Color {
        .white
    }

    static var appCompletionButton: Color {
        .green
    }

    static var appCompletionButtonForeground: Color {
        .white
    }
}

// View extension for easy dark mode colors
extension View {
    @ViewBuilder
    func appBackground(_ isDarkMode: Bool) -> some View {
        if isDarkMode {
            self.background(Color.appBackgroundDark)
        } else {
            self.background(Color.appBackground)
        }
    }

    @ViewBuilder
    func appSecondaryBackground(_ isDarkMode: Bool) -> some View {
        if isDarkMode {
            self.background(Color.appSecondaryBackgroundDark)
        } else {
            self.background(Color.appSecondaryBackground)
        }
    }
}

// Notification names
extension Notification.Name {
    static let darkModeChanged = Notification.Name("DarkModeChanged")
}

