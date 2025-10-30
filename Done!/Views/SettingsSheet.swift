//
//  SettingsSheet.swift
//  Done!
//
//  Minimal settings for app customization
//

import SwiftUI

struct SettingsSheet: View {
    @Environment(\.isDarkMode) var isDarkMode
    @Binding var isPresented: Bool
    @EnvironmentObject var viewModel: HabitsViewModel
    @EnvironmentObject var darkModeManager: DarkModeManager
    @AppStorage("haptic_feedback_enabled") private var hapticEnabled = true
    @AppStorage("show_streak_badges") private var showStreakBadges = true
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // Preferences
                Section {
                    Toggle(isOn: $hapticEnabled) {
                        Label("Haptic Feedback", systemImage: "hand.tap")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                    }
                    .tint(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                    
                    Toggle(isOn: $showStreakBadges) {
                        Label("Show Streaks", systemImage: "flame")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                    }
                    .tint(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                } header: {
                    Text("Preferences")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                }
                
                // Data
                Section {
                    Button(action: {
                        showingResetAlert = true
                    }) {
                        Label("Reset All Data", systemImage: "trash")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("Data")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                } footer: {
                    Text("This will delete all habits and completion data.")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                }
                
                // About
                Section {
                    HStack {
                        Text("Version")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                        Spacer()
                        Text("1.0")
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                    }
                    
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Label("Source Code", systemImage: "chevron.left.slash.chevron.right")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 12))
                                .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                        }
                    }
                } header: {
                    Text("About")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                }
            }
        }
        .alert("Reset All Data?", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                withAnimation {
                    viewModel.habits = []
                    UserDefaults.standard.removeObject(forKey: "done_habits_data")
                    UserDefaults.standard.removeObject(forKey: "has_launched_before")
                }
                isPresented = false
            }
        } message: {
            Text("This action cannot be undone. All habits and completion history will be permanently deleted.")
        }
    }
}


