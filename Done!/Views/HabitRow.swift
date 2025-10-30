//
//  HabitRow.swift
//  Done!
//
//  GitHub-style habit row with activity grid
//

import SwiftUI

struct HabitRow: View {
    let habit: Habit
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @State private var animateGrid = false
    @State private var showCompletionAnimation = false
    @State private var showDeleteConfirmation = false
    @State private var showingEditSheet = false

    private let squareSize: CGFloat = 28
    private let spacing: CGFloat = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with name, streak, delete, and completion button
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(habit.name)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)

                    if habit.currentStreak > 0 {
                        Text("\(habit.currentStreak) day streak")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)
                    }
                }

                Spacer()

                // Completion button
                CompletionButton(
                    habit: habit,
                    viewModel: viewModel,
                    showAnimation: $showCompletionAnimation
                )

                // Edit button
                Button(action: {
                    showingEditSheet = true
                }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.5))
                }
                .buttonStyle(PlainButtonStyle())

                // Delete button
                Button(action: {
                    showDeleteConfirmation = true
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.5))
                }
                .buttonStyle(PlainButtonStyle())
            }

            // Activity grid
            ActivityGrid(
                habit: habit,
                squareSize: squareSize,
                spacing: spacing,
                animateGrid: animateGrid
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isDarkMode ? Color.appBorderDark : Color.appBorder, lineWidth: 1.5)
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
                animateGrid = true
            }
        }
        .alert("Delete Habit?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                withAnimation(.easeOut(duration: 0.2)) {
                    viewModel.deleteHabit(habit)
                }
            }
        } message: {
            Text("This will permanently delete \"\(habit.name)\" and all its data.")
        }
        .sheet(isPresented: $showingEditSheet) {
            EditHabitSheet(
                habit: habit,
                viewModel: viewModel,
                isPresented: $showingEditSheet
            )
            .presentationDetents([.fraction(0.9)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
        }
    }
}

struct CompletionButton: View {
    let habit: Habit
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @Binding var showAnimation: Bool
    @State private var isPressed = false

    private var buttonColor: Color {
        if habit.isCompletedToday {
            return Color.appCompletionButton
        } else {
            return isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground
        }
    }

    private var iconColor: Color {
        if habit.isCompletedToday {
            return Color.appCompletionButtonForeground
        } else {
            return isDarkMode ? Color.appPrimaryButtonForegroundDark : Color.appPrimaryButtonForeground
        }
    }

    var body: some View {
        Button(action: {
            isPressed = true

            if habit.isCompletedToday {
                viewModel.undoToday(for: habit)
            } else {
                viewModel.completeToday(for: habit)
                showAnimation = true

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showAnimation = false
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }) {
            Image(systemName: habit.isCompletedToday ? "checkmark" : "plus")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(iconColor)
                .frame(width: 36, height: 36)
                .background(buttonColor)
                .clipShape(Circle())
                .scaleEffect(isPressed ? 0.9 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: habit.isCompletedToday)
    }
}

struct ActivityGrid: View {
    let habit: Habit
    let squareSize: CGFloat
    let spacing: CGFloat
    let animateGrid: Bool

    private let days = 30
    private let columns = 10
    private let rows = 3

    var body: some View {
        VStack(spacing: 0) {
            // Activity grid - 3 rows of 10 days each, spread across full width
            VStack(spacing: spacing) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<columns, id: \.self) { col in
                            let dayIndex = (row * columns) + col
                            if dayIndex < days {
                                ActivitySquare(
                                    habit: habit,
                                    dayOffset: days - 1 - dayIndex, // Reverse order - today on right
                                    size: squareSize,
                                    animateGrid: animateGrid,
                                    animationDelay: Double(dayIndex) * 0.015
                                )
                            } else {
                                Color.clear
                                    .frame(width: squareSize, height: squareSize)
                            }
                        }
                    }
                }
            }
        }
    }
}

struct ActivitySquare: View {
    let habit: Habit
    let dayOffset: Int
    let size: CGFloat
    let animateGrid: Bool
    let animationDelay: Double
    @Environment(\.isDarkMode) var isDarkMode
    
    private var date: Date {
        Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
    }
    
    private var isCompleted: Bool {
        habit.isCompleted(on: date)
    }
    
    private var isToday: Bool {
        date.isToday
    }
    
    private var isFuture: Bool {
        date > Date()
    }
    
    private var squareColor: Color {
        if isCompleted {
            switch habit.color {
            case "blue": return Color.blue
            case "green": return Color.green
            case "purple": return Color.purple
            case "cyan": return Color.cyan
            case "orange": return Color.orange
            case "red": return Color.red
            case "pink": return Color.pink
            case "indigo": return Color.indigo
            case "teal": return Color.teal
            case "mint": return Color.mint
            case "yellow": return Color.yellow
            case "brown": return Color.brown
            case "violet": return Color.purple.opacity(0.8)
            case "black": return Color.black
            // Handle dark variants
            case "blue_dark": return Color.blue.opacity(0.7)
            case "green_dark": return Color.green.opacity(0.7)
            case "purple_dark": return Color.purple.opacity(0.7)
            case "cyan_dark": return Color.cyan.opacity(0.7)
            case "orange_dark": return Color.orange.opacity(0.7)
            case "red_dark": return Color.red.opacity(0.7)
            case "pink_dark": return Color.pink.opacity(0.7)
            case "indigo_dark": return Color.indigo.opacity(0.7)
            case "teal_dark": return Color.teal.opacity(0.7)
            case "mint_dark": return Color.mint.opacity(0.7)
            case "yellow_dark": return Color.yellow.opacity(0.7)
            case "brown_dark": return Color.brown.opacity(0.7)
            case "violet_dark": return Color.purple.opacity(0.5)
            case "black_dark": return Color.black.opacity(0.8)
            default: return Color.green
            }
        } else {
            return Color(.systemGray6)
        }
    }
    
    var body: some View {
        ZStack {
            // Main square
            if isCompleted {
                // Filled square for completed days
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(squareColor)
                    .frame(width: size, height: size)
                    .shadow(
                        color: squareColor.opacity(0.35),
                        radius: 4,
                        x: 0,
                        y: 2
                    )
            } else {
                // Empty square with outline for skipped/incomplete days
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke((isDarkMode ? Color.appBorderDark : Color.appBorder).opacity(0.6), lineWidth: 1.5)
                    .frame(width: size, height: size)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill((isDarkMode ? Color.appTertiaryBackgroundDark : Color(.systemGray6)).opacity(0.3))
                    )
            }

            // Today indicator - always visible border
            if isToday {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary).opacity(isCompleted ? 0.7 : 0.6), lineWidth: 2.5)
                    .frame(width: size, height: size)
                    .padding(-1.5)
                    .scaleEffect(isToday ? (isCompleted ? 1.05 : 1.0) : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isCompleted)
            }
        }
        .opacity(animateGrid ? 1 : 0)
        .scaleEffect(animateGrid ? 1 : 0.8)
        .animation(.easeOut(duration: 0.4).delay(animationDelay), value: animateGrid)
        .opacity(isFuture ? 0.1 : 1)
    }
}
