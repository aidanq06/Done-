//
//  HabitsViewModel.swift
//  Done!
//
//  ViewModel managing habit state and persistence
//

import SwiftUI
import Combine
import UIKit

@MainActor
class HabitsViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    
    private let saveKey = "done_habits_data"
    private var hapticGenerator = UIImpactFeedbackGenerator(style: .light)
    
    init() {
        loadHabits()
        hapticGenerator.prepare()
    }
    
    // Add a new habit
    func addHabit(name: String, color: String = "green") {
        let habit = Habit(name: name, color: color)
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            habits.append(habit)
        }
        
        // Force immediate update
        objectWillChange.send()
        saveHabits()
        hapticGenerator.impactOccurred()
        
        print("Added habit: \(name) with color: \(color)")
    }
    
    // Complete habit for today
    func completeToday(for habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            habits[index].completeToday()
        }
        
        // Force immediate update
        objectWillChange.send()
        saveHabits()
        
        // Success haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    // Undo today's completion
    func undoToday(for habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            habits[index].undoToday()
        }
        
        // Force immediate update
        objectWillChange.send()
        saveHabits()
        
        // Light haptic for undo
        hapticGenerator.impactOccurred()
    }
    
    // Toggle completion for a habit on a specific date
    func toggleCompletion(for habit: Habit, on date: Date) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        
        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
            habits[index].toggleCompletion(for: date)
        }
        
        saveHabits()
        
        // Stronger haptic for completion
        let wasCompleted = habits[index].isCompleted(on: date)
        if wasCompleted {
            hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
            hapticGenerator.prepare()
            hapticGenerator.impactOccurred()
        } else {
            hapticGenerator = UIImpactFeedbackGenerator(style: .light)
            hapticGenerator.prepare()
            hapticGenerator.impactOccurred()
        }
    }
    
    // Update a habit
    func updateHabit(_ habit: Habit, name: String, color: String) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            habits[index].name = name
            habits[index].color = color
        }
        
        // Force immediate update
        objectWillChange.send()
        saveHabits()
        hapticGenerator.impactOccurred()
    }
    
    // Delete a habit
    func deleteHabit(_ habit: Habit) {
        withAnimation(.easeOut(duration: 0.2)) {
            habits.removeAll { $0.id == habit.id }
        }
        // Force immediate update
        objectWillChange.send()
        saveHabits()
    }
    
    // Get completion count for a specific date across all habits
    func completionCount(for date: Date) -> Int {
        habits.reduce(0) { count, habit in
            count + (habit.isCompleted(on: date) ? 1 : 0)
        }
    }
    
    // Get completion rate for a specific date
    func completionRate(for date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        let completed = Double(completionCount(for: date))
        return completed / Double(habits.count)
    }
    
    // Persistence
    private func saveHabits() {
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadHabits() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let decoded = try? JSONDecoder().decode([Habit].self, from: data) else {
            // Load with sample data for demo
            loadSampleHabits()
            return
        }
        habits = decoded
    }
    
    private func loadSampleHabits() {
        var sampleHabits: [Habit] = []
        
        // Create sample habits with some completion data
        var meditation = Habit(name: "Meditate", color: "blue")
        var exercise = Habit(name: "Exercise", color: "green")
        var reading = Habit(name: "Read", color: "purple")
        var water = Habit(name: "Drink Water", color: "cyan")
        
        // Add some sample completions for visual effect
        let calendar = Calendar.current
        let today = Date()
        
        for i in 0..<30 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                // Create a realistic pattern of completions
                if i < 5 || (i % 3 != 0 && i < 20) {
                    meditation.completions.insert(date.dateString)
                }
                if i < 3 || (i % 2 == 0 && i < 15) {
                    exercise.completions.insert(date.dateString)
                }
                if i < 7 || (i % 4 != 0 && i < 25) {
                    reading.completions.insert(date.dateString)
                }
                if i < 10 || i % 3 != 2 {
                    water.completions.insert(date.dateString)
                }
            }
        }
        
        sampleHabits = [meditation, exercise, reading, water]
        habits = sampleHabits
        saveHabits()
    }
}
