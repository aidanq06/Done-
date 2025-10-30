//
//  Extensions.swift
//  Done!
//
//  Utility extensions for cleaner code
//

import SwiftUI

// MARK: - View Extensions

extension View {
    func smoothAnimation() -> some View {
        self.animation(.spring(response: 0.35, dampingFraction: 0.85), value: UUID())
    }
    
    func delayedAppear(delay: Double = 0, action: @escaping () -> Void) -> some View {
        self.onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                action()
            }
        }
    }
}

// MARK: - Color Extensions

extension Color {
    static let habitGreen = Color.green
    static let habitBlue = Color.blue
    static let habitPurple = Color.purple
    static let habitCyan = Color.cyan
    static let habitOrange = Color.orange
    
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    static let backgroundTertiary = Color(.tertiarySystemBackground)
    
    // Custom dark mode colors that are not pure black
    static let customBackground = Color(UIColor { traitCollection in
        if traitCollection.userInterfaceStyle == .dark {
            return UIColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0) // Very dark blue-gray
        } else {
            return UIColor.systemBackground
        }
    })
    
    static let customSecondaryBackground = Color(UIColor { traitCollection in
        if traitCollection.userInterfaceStyle == .dark {
            return UIColor(red: 0.08, green: 0.08, blue: 0.12, alpha: 1.0) // Slightly lighter
        } else {
            return UIColor.secondarySystemBackground
        }
    })
    
    static let customTertiaryBackground = Color(UIColor { traitCollection in
        if traitCollection.userInterfaceStyle == .dark {
            return UIColor(red: 0.12, green: 0.12, blue: 0.16, alpha: 1.0) // Even lighter
        } else {
            return UIColor.tertiarySystemBackground
        }
    })
    
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    
    static func habitColor(from string: String) -> Color {
        switch string {
        case "blue": return .habitBlue
        case "green": return .habitGreen
        case "purple": return .habitPurple
        case "cyan": return .habitCyan
        case "orange": return .habitOrange
        default: return .habitGreen
        }
    }
}

// MARK: - Haptic Feedback

struct HapticFeedback {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }
    
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
    
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
    
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
}

// MARK: - Custom Transitions

extension AnyTransition {
    static var scaleAndFade: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.9).combined(with: .opacity),
            removal: .scale(scale: 1.1).combined(with: .opacity)
        )
    }
    
    static var slideAndFade: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        )
    }
}


