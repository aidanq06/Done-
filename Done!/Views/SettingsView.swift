//
//  SettingsView.swift
//  Done!
//
//  Ultra-minimalistic settings view
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var darkModeManager: DarkModeManager
    @Environment(\.isDarkMode) var isDarkMode
    @State private var animateSettings = false

    var body: some View {
        NavigationView {
            ZStack {
                (isDarkMode ? Color.appBackgroundDark : Color.appBackground)
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Dark Mode
                        SettingRow(
                            icon: isDarkMode ? "sun.max.fill" : "moon.fill",
                            title: "Dark Mode",
                            subtitle: isDarkMode ? "Switch to light theme" : "Switch to dark theme",
                            animateSettings: animateSettings,
                            animationDelay: 0.1
                        ) {
                            Toggle("", isOn: Binding(
                                get: { isDarkMode },
                                set: { newValue in
                                    darkModeManager.toggle()
                                }
                            ))
                            .labelsHidden()
                            .tint(isDarkMode ? .appPrimaryDark : .appPrimary)
                        }
                        
                        // Clean Reminder Section
                        ReminderView()
                            .opacity(animateSettings ? 1 : 0)
                            .offset(y: animateSettings ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: animateSettings)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)
                    }
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
                    animateSettings = true
                }
            }
        }
    }
    
}

struct SettingRow<Content: View>: View {
    @Environment(\.isDarkMode) var isDarkMode
    let icon: String
    let title: String
    let subtitle: String
    let animateSettings: Bool
    let animationDelay: Double
    let action: () -> Content
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
                ZStack {
                    Circle()
                        .fill((isDarkMode ? Color.appPrimaryDark : Color.appPrimary).opacity(0.08))
                        .frame(width: 50, height: 50)

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
            }

            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)

                Text(subtitle)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
            }

            Spacer()

            // Action
            action()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isDarkMode ? Color.appBorderDark : Color.appBorder, lineWidth: 1.5)
        )
        .opacity(animateSettings ? 1 : 0)
        .offset(y: animateSettings ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(animationDelay), value: animateSettings)
    }
}


#Preview {
    SettingsView()
}
