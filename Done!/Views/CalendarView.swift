//
//  CalendarView.swift
//  Done!
//
//  Calendar heatmap showing completion density
//

import SwiftUI

struct CalendarView: View {
    @Environment(\.isDarkMode) var isDarkMode
    @ObservedObject var viewModel: HabitsViewModel
    @State private var selectedDate: Date? = nil
    @State private var animateGrid = false
    @State private var refreshTrigger = false

    private let columns = Array(repeating: GridItem(.fixed(44), spacing: 4), count: 7)
    private let monthsToShow = 3

    var body: some View {
        ZStack {
            // Dynamic background
            (isDarkMode ? Color.appBackgroundDark : Color.appBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    Text("Calendar")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 24)
                    
                    // Calendar grid
                    VStack(spacing: 32) {
                        ForEach(0..<monthsToShow, id: \.self) { monthOffset in
                            MonthView(
                                viewModel: viewModel,
                                monthOffset: monthOffset,
                                selectedDate: $selectedDate,
                                animateGrid: animateGrid,
                                refreshTrigger: refreshTrigger
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            
            // Selected date detail overlay
            if let date = selectedDate {
                VStack {
                    Spacer()
                    
                    DateDetailView(
                        date: date,
                        viewModel: viewModel,
                        selectedDate: $selectedDate
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .onAppear {
            // Force refresh before animation
            refreshTrigger.toggle()
            
            // Small delay to ensure data is refreshed before animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.8)) {
                    animateGrid = true
                }
            }
        }
        .onReceive(viewModel.$habits) { _ in
            // Refresh whenever habits change
            refreshTrigger.toggle()
        }
    }
}

struct MonthView: View {
    @Environment(\.isDarkMode) var isDarkMode
    let viewModel: HabitsViewModel
    let monthOffset: Int
    @Binding var selectedDate: Date?
    let animateGrid: Bool
    let refreshTrigger: Bool
    
    private var month: Date {
        Calendar.current.date(byAdding: .month, value: -monthOffset, to: Date()) ?? Date()
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    private var daysInMonth: [Date?] {
        guard let monthRange = Calendar.current.range(of: .day, in: .month, for: month),
              let firstOfMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: month)) else {
            return []
        }
        
        let firstWeekday = Calendar.current.component(.weekday, from: firstOfMonth) - 1
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)
        
        for day in monthRange {
            if let date = Calendar.current.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        
        // Fill remaining days to complete the grid
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Month header
            Text(monthName)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)

            // Weekday labels
            HStack(spacing: 4) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                        .frame(width: 44)
                }
            }
            
            // Days grid
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(44), spacing: 4), count: 7), spacing: 4) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                                DayCell(
                                    date: date,
                                    viewModel: viewModel,
                                    selectedDate: $selectedDate,
                                    animateGrid: animateGrid,
                                    animationDelay: Double(index) * 0.01,
                                    refreshTrigger: refreshTrigger
                                )
                    } else {
                        Color.clear
                            .frame(width: 44, height: 44)
                    }
                }
            }
        }
    }
}

struct DayCell: View {
    @Environment(\.isDarkMode) var isDarkMode
    let date: Date
    let viewModel: HabitsViewModel
    @Binding var selectedDate: Date?
    let animateGrid: Bool
    let animationDelay: Double
    let refreshTrigger: Bool

    @State private var isPressed = false
    
    private var isToday: Bool {
        date.isToday
    }
    
    private var isFuture: Bool {
        date > Date()
    }
    
    private var isSelected: Bool {
        if let selected = selectedDate {
            return Calendar.current.isDate(date, inSameDayAs: selected)
        }
        return false
    }
    
    private var completionRate: Double {
        viewModel.completionRate(for: date)
    }
    
    private var cellColor: Color {
        if isFuture {
            return Color(.systemGray6)
        }
        
        if completionRate == 0 {
            return Color(.systemGray6)
        } else if completionRate < 0.33 {
            return Color.green.opacity(0.3)
        } else if completionRate < 0.66 {
            return Color.green.opacity(0.6)
        } else if completionRate < 1.0 {
            return Color.green.opacity(0.85)
        } else {
            return Color.green
        }
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(cellColor)
                .opacity(animateGrid ? 1 : 0)
                .animation(.easeOut(duration: 0.4).delay(animationDelay), value: animateGrid)
            
            Text(dayNumber)
                .font(.system(size: 14, weight: isToday ? .semibold : .medium, design: .rounded))
                .foregroundColor(completionRate > 0.66 && !isFuture ? .white : (isDarkMode ? Color.appPrimaryDark : Color.appPrimary))

            if isToday {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isDarkMode ? Color.appPrimaryDark : Color.appPrimary, lineWidth: 2)
            }
            
            if isSelected {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.blue, lineWidth: 2)
            }
        }
        .frame(width: 44, height: 44)
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .opacity(isFuture ? 0.3 : 1)
        .disabled(isFuture)
        .onTapGesture {
            if !isFuture {
                isPressed = true
                
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    if isSelected {
                        selectedDate = nil
                    } else {
                        selectedDate = date
                    }
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
            }
        }
    }
}

struct DateDetailView: View {
    @Environment(\.isDarkMode) var isDarkMode
    let date: Date
    let viewModel: HabitsViewModel
    @Binding var selectedDate: Date?
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: date)
    }
    
    private var completedHabits: [Habit] {
        viewModel.habits.filter { $0.isCompleted(on: date) }
    }
    
    private var incompleteHabits: [Habit] {
        viewModel.habits.filter { !$0.isCompleted(on: date) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 16)

            // Date header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dateString)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appPrimaryDark : Color.appPrimary)

                    Text("\(completedHabits.count) of \(viewModel.habits.count) completed")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                }

                Spacer()

                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedDate = nil
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.5))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            
            // Habits list
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !completedHabits.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Completed")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                                .padding(.horizontal, 20)

                            ForEach(completedHabits) { habit in
                                HabitDetailRow(habit: habit, isCompleted: true)
                            }
                        }
                    }

                    if !incompleteHabits.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Not completed")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                                .padding(.horizontal, 20)
                            
                            ForEach(incompleteHabits) { habit in
                                HabitDetailRow(habit: habit, isCompleted: false)
                            }
                        }
                    }
                }
                .padding(.bottom, 40)
            }
            .frame(maxHeight: 300)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(isDarkMode ? Color.appSecondaryBackgroundDark : Color.appSecondaryBackground)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
        )
    }
}

struct HabitDetailRow: View {
    @Environment(\.isDarkMode) var isDarkMode
    let habit: Habit
    let isCompleted: Bool

    private var habitColor: Color {
        switch habit.color {
        case "blue": return Color.blue
        case "green": return Color.green
        case "purple": return Color.purple
        case "cyan": return Color.cyan
        case "orange": return Color.orange
        default: return Color.green
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(isCompleted ? habitColor : (isDarkMode ? Color.appTertiaryBackgroundDark : Color(.systemGray5)))
                .frame(width: 8, height: 8)

            Text(habit.name)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(isCompleted ? (isDarkMode ? Color.appPrimaryDark : Color.appPrimary) : (isDarkMode ? Color.appSecondaryDark : Color.appSecondary))

            Spacer()

            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(habitColor)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
