//
//  ReminderManager.swift
//  Done!
//
//  Clean reminder management with actual functionality
//

import SwiftUI
import UserNotifications

@MainActor
class ReminderManager: ObservableObject {
    @Published var isEnabled: Bool = false
    @Published var reminderTime: Date = Calendar.current.date(from: DateComponents(hour: 21, minute: 0)) ?? Date()
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    init() {
        loadSettings()
        requestNotificationPermission()
    }
    
    // MARK: - Settings Management
    
    private func loadSettings() {
        isEnabled = UserDefaults.standard.bool(forKey: "reminder_enabled")
        
        // Check if hour has been set before (use object to distinguish between 0 and unset)
        if UserDefaults.standard.object(forKey: "reminder_hour") != nil {
            let hour = UserDefaults.standard.integer(forKey: "reminder_hour")
            let minute = UserDefaults.standard.integer(forKey: "reminder_minute")
            
            if let time = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) {
                reminderTime = time
            }
        }
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(isEnabled, forKey: "reminder_enabled")
        
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        UserDefaults.standard.set(components.hour ?? 21, forKey: "reminder_hour")
        UserDefaults.standard.set(components.minute ?? 0, forKey: "reminder_minute")
    }
    
    // MARK: - Notification Management
    
    func requestNotificationPermission() {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Notification permission error: \(error.localizedDescription)")
                }
                
                if !granted {
                    print("Notification permission denied")
                    self.isEnabled = false
                    self.saveSettings()
                } else {
                    print("Notification permission granted")
                    // Schedule reminder immediately if enabled
                    if self.isEnabled {
                        self.scheduleReminder()
                    }
                }
            }
        }
    }
    
    func toggleReminders() {
        if !isEnabled {
            // Request permission before enabling
            notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                DispatchQueue.main.async {
                    if granted {
                        self.isEnabled = true
                        self.saveSettings()
                        self.scheduleReminder()
                    } else {
                        // Permission denied, show alert or handle gracefully
                        print("Notification permission denied")
                    }
                }
            }
        } else {
            // Disable reminders
            isEnabled = false
            saveSettings()
            cancelReminder()
        }
    }
    
    func updateReminderTime(_ newTime: Date) {
        reminderTime = newTime
        saveSettings()
        
        if isEnabled {
            scheduleReminder()
        }
    }
    
    private func scheduleReminder() {
        cancelReminder() // Cancel existing reminder first
        
        let content = UNMutableNotificationContent()
        content.title = "Time to track your habits!"
        content.body = "Don't forget to check off your habits for today."
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_habit_reminder",
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Failed to schedule reminder: \(error.localizedDescription)")
            } else {
                print("Successfully scheduled daily reminder for \(self.formattedTime)")
            }
        }
    }
    
    private func cancelReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["daily_habit_reminder"])
    }
    
    // MARK: - Convenience Properties
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: reminderTime)
    }
    
    var timeComponents: (hour: Int, minute: Int) {
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        return (hour: components.hour ?? 21, minute: components.minute ?? 0)
    }
}
