//
//  ReminderView.swift
//  Done!
//
//  Clean, simple reminder interface
//

import SwiftUI

struct ReminderView: View {
    @Environment(\.isDarkMode) var isDarkMode
    @StateObject private var reminderManager = ReminderManager()
    @State private var showingTimePicker = false

    var body: some View {
        VStack(spacing: 24) {
            // Reminder Toggle
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill((isDarkMode ? Color.appPrimaryDark : Color.appPrimary).opacity(0.08))
                        .frame(width: 50, height: 50)

                    Image(systemName: reminderManager.isEnabled ? "bell.fill" : "bell.slash")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                }

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Reminder")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)

                    Text(reminderManager.isEnabled ? "Remind me at \(reminderManager.formattedTime)" : "Get reminded to track habits")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                }

                Spacer()

                // Toggle
                Toggle("", isOn: Binding(
                    get: { reminderManager.isEnabled },
                    set: { _ in reminderManager.toggleReminders() }
                ))
                .labelsHidden()
                .tint(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isDarkMode ? Color.appBorderDark : Color.appBorder, lineWidth: 1.5)
            )
            
            // Time Selection (only show when enabled)
            if reminderManager.isEnabled {
                VStack(spacing: 16) {
                    Text("Reminder Time")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Clean time display with tap to change
                    Button(action: {
                        showingTimePicker = true
                    }) {
                        HStack {
                            Text(reminderManager.formattedTime)
                                .font(.system(size: 32, weight: .light, design: .rounded))
                                .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isDarkMode ? Color.appSecondaryBackgroundDark : Color.appSecondaryBackground)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(isDarkMode ? Color.appBorderDark : Color.appBorder, lineWidth: 1.5)
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .move(edge: .top).combined(with: .opacity)
                ))
            }
        }
        .sheet(isPresented: $showingTimePicker) {
            TimePickerSheet(reminderManager: reminderManager)
        }
    }
}

struct TimePickerSheet: View {
    @Environment(\.isDarkMode) var isDarkMode
    @ObservedObject var reminderManager: ReminderManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTime: Date

    init(reminderManager: ReminderManager) {
        self.reminderManager = reminderManager
        self._selectedTime = State(initialValue: reminderManager.reminderTime)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Clean time picker
                DatePicker(
                    "Select Time",
                    selection: $selectedTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding(.horizontal, 20)
                .padding(.vertical, 40)

                Spacer()

                // Save button
                Button(action: {
                    reminderManager.updateReminderTime(selectedTime)
                    dismiss()
                }) {
                    Text("Set Reminder")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appPrimaryButtonForegroundDark : Color.appPrimaryButtonForeground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground)
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
            .background(isDarkMode ? Color.appBackgroundDark : Color.appBackground)
            .navigationTitle("Reminder Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                }
            }
        }
    }
}

#Preview {
    ReminderView()
        .padding()
}

