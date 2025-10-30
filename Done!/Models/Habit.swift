//
//  Habit.swift
//  Done!
//
//  Core data model for habits
//

import SwiftUI

struct Habit: Identifiable, Codable {
    let id: UUID
    var name: String
    var color: String
    var createdDate: Date
    var completions: Set<String> // Store dates as "yyyy-MM-dd" strings for simplicity
    
    init(name: String, color: String = "green") {
        self.id = UUID()
        self.name = name
        self.color = color
        self.createdDate = Date()
        self.completions = []
    }
    
    // Check if habit is completed for a specific date
    func isCompleted(on date: Date) -> Bool {
        let dateString = date.dateString
        return completions.contains(dateString)
    }
    
    // Check if habit is completed today
    var isCompletedToday: Bool {
        isCompleted(on: Date())
    }
    
    // Complete habit for today
    mutating func completeToday() {
        let today = Date()
        let dateString = today.dateString
        completions.insert(dateString)
    }
    
    // Undo today's completion
    mutating func undoToday() {
        let today = Date()
        let dateString = today.dateString
        completions.remove(dateString)
    }
    
    // Toggle completion for a date
    mutating func toggleCompletion(for date: Date) {
        let dateString = date.dateString
        if completions.contains(dateString) {
            completions.remove(dateString)
        } else {
            completions.insert(dateString)
        }
    }
    
    // Get current streak
    var currentStreak: Int {
        var streak = 0
        var checkDate = Date()
        
        while isCompleted(on: checkDate) {
            streak += 1
            checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        
        return streak
    }
    
    // Get completion rate for last 30 days
    var completionRate: Double {
        let days = 30
        var completed = 0
        var date = Date()
        
        for _ in 0..<days {
            if isCompleted(on: date) {
                completed += 1
            }
            date = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
        }
        
        return Double(completed) / Double(days)
    }
    
    // Get last 30 days for GitHub-style grid
    var last30Days: [Date] {
        var days: [Date] = []
        for i in 0..<30 {
            if let date = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                days.append(date)
            }
        }
        return days.reversed() // Most recent first
    }
}

// Date extension for clean string conversion
extension Date {
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "America/New_York") // EST
        return formatter.string(from: self)
    }
    
    static func from(dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "America/New_York") // EST
        return formatter.date(from: dateString)
    }
    
    var startOfDay: Date {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar.startOfDay(for: self)
    }
    
    var isToday: Bool {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar.isDateInToday(self)
    }
}
