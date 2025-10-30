//
//  HabitsView.swift
//  Done!
//
//  Premium habits view with elegant design
//

import SwiftUI

struct HabitsView: View {
    @EnvironmentObject var viewModel: HabitsViewModel
    @EnvironmentObject var darkModeManager: DarkModeManager
    @Environment(\.isDarkMode) var isDarkMode
    @State private var showingAddHabit = false
    @State private var showingSettings = false
    @State private var newHabitName = ""
    @State private var selectedColor = "green"
    @FocusState private var isInputFocused: Bool
    @State private var animateCards = false

    var body: some View {
        ZStack {
            // Pure, clean background
            (isDarkMode ? Color.appBackgroundDark : Color.white)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Elegant header with more spacing
                    VStack(spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Habits")
                                    .font(.system(size: 40, weight: .bold, design: .rounded))
                                    .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)
                                
                                if !viewModel.habits.isEmpty {
                                    Text("\(viewModel.habits.count) active")
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.6))
                                }
                            }
                            
                            Spacer()
                            
                            // Refined settings button
                            Button(action: {
                                showingSettings = true
                            }) {
                                Image(systemName: "gearshape")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.7))
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill((isDarkMode ? Color.appTertiaryBackgroundDark : Color(white: 0.96)).opacity(0.6))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                    
                    // Habits list with elegant spacing
                    if viewModel.habits.isEmpty {
                        // Beautiful empty state
                        VStack(spacing: 20) {
                            Spacer()
                                .frame(height: 100)
                            
                            ZStack {
                                Circle()
                                    .fill((isDarkMode ? Color.appTertiaryBackgroundDark : Color(white: 0.96)))
                                    .frame(width: 120, height: 120)
                                
                                Image(systemName: "sparkles")
                                    .font(.system(size: 50, weight: .light))
                                    .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.4))
                            }
                            
                            VStack(spacing: 12) {
                                Text("No habits yet")
                                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                                    .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)
                                
                                Text("Tap the button below to create\nyour first habit")
                                    .font(.system(size: 16, weight: .regular, design: .rounded))
                                    .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.7))
                                    .multilineTextAlignment(.center)
                            }
                            
                            Spacer()
                                .frame(height: 100)
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(spacing: 20) {
                            ForEach(Array(viewModel.habits.enumerated()), id: \.element.id) { index, habit in
                                PremiumHabitRow(habit: habit, viewModel: viewModel)
                                    .opacity(animateCards ? 1 : 0)
                                    .offset(y: animateCards ? 0 : 20)
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.8)
                                        .delay(Double(index) * 0.05),
                                        value: animateCards
                                    )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 140)
                    }
                }
            }
            
            // Refined floating add button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    
                    Button(action: {
                        showingAddHabit = true
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.accentColor,
                                            Color.accentColor.opacity(0.8)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 64, height: 64)
                                .shadow(color: Color.accentColor.opacity(0.3), radius: 12, x: 0, y: 6)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 34)
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animateCards = true
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            AddHabitSheet(
                viewModel: viewModel,
                isPresented: $showingAddHabit,
                habitName: $newHabitName,
                selectedColor: $selectedColor
            )
            .presentationDetents([.fraction(0.9)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(darkModeManager)
        }
    }
}

struct PremiumHabitRow: View {
    let habit: Habit
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @State private var animateGrid = false
    @State private var showDeleteConfirmation = false
    @State private var showingEditSheet = false
    @State private var isPressed = false

    private let squareSize: CGFloat = 26
    private let spacing: CGFloat = 5

    var body: some View {
        VStack(spacing: 0) {
            // Premium card with subtle shadow
            VStack(alignment: .leading, spacing: 20) {
                // Header section
                HStack(alignment: .top, spacing: 16) {
                    // Habit info
                    VStack(alignment: .leading, spacing: 6) {
                        Text(habit.name)
                            .font(.system(size: 22, weight: .semibold, design: .rounded))
                            .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)
                        
                        HStack(spacing: 12) {
                            if habit.currentStreak > 0 {
                                HStack(spacing: 4) {
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.orange)
                                    
                                    Text("\(habit.currentStreak) day streak")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.8))
                                }
                            }
                            
                            if habit.completionRate > 0 {
                                Text("\(Int(habit.completionRate * 100))% completion")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.6))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Action buttons in a refined group
                    HStack(spacing: 8) {
                        // Completion button - larger and more prominent
                        PremiumCompletionButton(
                            habit: habit,
                            viewModel: viewModel
                        )
                        
                        // Edit button
                        Button(action: {
                            showingEditSheet = true
                        }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.6))
                                .frame(width: 36, height: 36)
                                .background(
                                    Circle()
                                        .fill((isDarkMode ? Color.appTertiaryBackgroundDark : Color(white: 0.96)).opacity(0.6))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                // Activity grid with refined styling
                PremiumActivityGrid(
                    habit: habit,
                    squareSize: squareSize,
                    spacing: spacing,
                    animateGrid: animateGrid
                )
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isDarkMode ? Color.appSecondaryBackgroundDark : Color.white)
                    .shadow(
                        color: isDarkMode ? Color.black.opacity(0.3) : Color.black.opacity(0.04),
                        radius: 12,
                        x: 0,
                        y: 4
                    )
            )
        }
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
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

struct PremiumCompletionButton: View {
    let habit: Habit
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @State private var isPressed = false

    private var buttonColor: Color {
        if habit.isCompletedToday {
            return Color.green
        } else {
            return isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground
        }
    }

    private var iconColor: Color {
        if habit.isCompletedToday {
            return .white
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
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isPressed = false
            }
        }) {
            ZStack {
                Circle()
                    .fill(buttonColor)
                    .frame(width: 44, height: 44)
                    .shadow(
                        color: habit.isCompletedToday ? Color.green.opacity(0.3) : Color.clear,
                        radius: 8,
                        x: 0,
                        y: 4
                    )
                
                Image(systemName: habit.isCompletedToday ? "checkmark" : "plus")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(iconColor)
            }
        }
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: habit.isCompletedToday)
    }
}

struct PremiumActivityGrid: View {
    let habit: Habit
    let squareSize: CGFloat
    let spacing: CGFloat
    let animateGrid: Bool

    private let days = 30
    private let columns = 10
    private let rows = 3

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<columns, id: \.self) { col in
                        let dayIndex = (row * columns) + col
                        if dayIndex < days {
                            PremiumActivitySquare(
                                habit: habit,
                                dayOffset: days - 1 - dayIndex,
                                size: squareSize,
                                animateGrid: animateGrid,
                                animationDelay: Double(dayIndex) * 0.012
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

struct PremiumActivitySquare: View {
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
            if isCompleted {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(squareColor)
                    .frame(width: size, height: size)
                    .shadow(
                        color: squareColor.opacity(0.4),
                        radius: 3,
                        x: 0,
                        y: 2
                    )
            } else {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke((isDarkMode ? Color.appBorderDark : Color(white: 0.85)).opacity(0.5), lineWidth: 1.5)
                    .frame(width: size, height: size)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill((isDarkMode ? Color.appTertiaryBackgroundDark : Color(white: 0.97)).opacity(0.5))
                    )
            }

            if isToday {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary).opacity(isCompleted ? 0.6 : 0.5), lineWidth: 2.5)
                    .frame(width: size, height: size)
                    .padding(-1.5)
            }
        }
        .opacity(animateGrid ? 1 : 0)
        .scaleEffect(animateGrid ? 1 : 0.85)
        .animation(.easeOut(duration: 0.35).delay(animationDelay), value: animateGrid)
        .opacity(isFuture ? 0.15 : 1)
    }
}

// Keep the existing AddHabitSheet and EditHabitSheet
struct AddHabitSheet: View {
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @Binding var isPresented: Bool
    @Binding var habitName: String
    @Binding var selectedColor: String
    @FocusState private var isInputFocused: Bool

    private let colorPairs: [(String, Color, Color)] = [
        ("red", Color(red: 1.0, green: 0.3, blue: 0.3), Color(red: 0.8, green: 0.2, blue: 0.2)),
        ("orange", Color(red: 1.0, green: 0.6, blue: 0.2), Color(red: 0.9, green: 0.4, blue: 0.1)),
        ("yellow", Color(red: 1.0, green: 0.9, blue: 0.2), Color(red: 0.9, green: 0.7, blue: 0.1)),
        ("green", Color(red: 0.3, green: 0.8, blue: 0.3), Color(red: 0.2, green: 0.6, blue: 0.2)),
        ("blue", Color(red: 0.2, green: 0.6, blue: 1.0), Color(red: 0.1, green: 0.4, blue: 0.8)),
        ("purple", Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.4, green: 0.2, blue: 0.7)),
        ("black", Color(red: 0.3, green: 0.3, blue: 0.3), Color(red: 0.1, green: 0.1, blue: 0.1))
    ]

    var body: some View {
        VStack(spacing: 0) {
            (isDarkMode ? Color.appBackgroundDark : Color.appBackground)
                .ignoresSafeArea()

            HStack {
                Spacer()
                Button(action: {
                    isPresented = false
                    habitName = ""
                    selectedColor = "green"
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)
                        .frame(width: 28, height: 28)
                }
            }
            .padding(.top, 20)
            .padding(.horizontal, 24)

            VStack(spacing: 48) {
                Text("New Habit")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)
                    .padding(.top, 20)

                VStack(spacing: 16) {
                    TextField("Enter habit name", text: $habitName)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 16)
                        .background(
                            Rectangle()
                                .fill(Color.clear)
                                .overlay(
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.3))
                                        .offset(y: 16)
                                )
                        )
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .focused($isInputFocused)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isInputFocused = true
                            }
                        }
                }

                VStack(spacing: 24) {
                    Text("Color")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        ForEach(colorPairs, id: \.0) { colorName, lightColor, darkColor in
                            HStack(spacing: 16) {
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedColor = colorName
                                    }
                                }) {
                                    Circle()
                                        .fill(lightColor)
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary), lineWidth: selectedColor == colorName ? 2 : 0)
                                                .frame(width: 48, height: 48)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())

                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedColor = colorName + "_dark"
                                    }
                                }) {
                                    Circle()
                                        .fill(darkColor)
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary), lineWidth: selectedColor == colorName + "_dark" ? 2 : 0)
                                                .frame(width: 48, height: 48)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }

                Spacer()

                Button(action: {
                    if !habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        viewModel.addHabit(name: habitName.trimmingCharacters(in: .whitespacesAndNewlines), color: selectedColor)
                        isPresented = false
                        habitName = ""
                        selectedColor = "green"
                    }
                }) {
                    Text("Create")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? .appPrimaryButtonForegroundDark : .appPrimaryButtonForeground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground)
                        )
                }
                .disabled(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.3 : 1.0)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)
        }
        .background(isDarkMode ? Color.appBackgroundDark : Color.appBackground)
    }
}

struct EditHabitSheet: View {
    let habit: Habit
    let viewModel: HabitsViewModel
    @Environment(\.isDarkMode) var isDarkMode
    @Binding var isPresented: Bool
    @State private var habitName: String
    @State private var selectedColor: String
    @FocusState private var isInputFocused: Bool

    private let colorPairs: [(String, Color, Color)] = [
        ("red", Color(red: 1.0, green: 0.3, blue: 0.3), Color(red: 0.8, green: 0.2, blue: 0.2)),
        ("orange", Color(red: 1.0, green: 0.6, blue: 0.2), Color(red: 0.9, green: 0.4, blue: 0.1)),
        ("yellow", Color(red: 1.0, green: 0.9, blue: 0.2), Color(red: 0.9, green: 0.7, blue: 0.1)),
        ("green", Color(red: 0.3, green: 0.8, blue: 0.3), Color(red: 0.2, green: 0.6, blue: 0.2)),
        ("blue", Color(red: 0.2, green: 0.6, blue: 1.0), Color(red: 0.1, green: 0.4, blue: 0.8)),
        ("purple", Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.4, green: 0.2, blue: 0.7)),
        ("black", Color(red: 0.3, green: 0.3, blue: 0.3), Color(red: 0.1, green: 0.1, blue: 0.1))
    ]

    init(habit: Habit, viewModel: HabitsViewModel, isPresented: Binding<Bool>) {
        self.habit = habit
        self.viewModel = viewModel
        self._isPresented = isPresented
        self._habitName = State(initialValue: habit.name)
        self._selectedColor = State(initialValue: habit.color)
    }

    var body: some View {
        VStack(spacing: 0) {
            (isDarkMode ? Color.appBackgroundDark : Color.appBackground)
                .ignoresSafeArea()

            HStack {
                Spacer()
                Button(action: {
                    isPresented = false
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)
                        .frame(width: 28, height: 28)
                }
            }
            .padding(.top, 20)
            .padding(.horizontal, 24)

            VStack(spacing: 48) {
                Text("Edit Habit")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(isDarkMode ? .appPrimaryDark : .appPrimary)
                    .padding(.top, 20)

                VStack(spacing: 16) {
                    TextField("Enter habit name", text: $habitName)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 16)
                        .background(
                            Rectangle()
                                .fill(Color.clear)
                                .overlay(
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor((isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.3))
                                        .offset(y: 16)
                                )
                        )
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .focused($isInputFocused)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isInputFocused = true
                            }
                        }
                }

                VStack(spacing: 24) {
                    Text("Color")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(isDarkMode ? .appSecondaryDark : .appSecondary)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        ForEach(colorPairs, id: \.0) { colorName, lightColor, darkColor in
                            HStack(spacing: 16) {
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedColor = colorName
                                    }
                                }) {
                                    Circle()
                                        .fill(lightColor)
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary), lineWidth: selectedColor == colorName ? 2 : 0)
                                                .frame(width: 48, height: 48)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())

                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedColor = colorName + "_dark"
                                    }
                                }) {
                                    Circle()
                                        .fill(darkColor)
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke((isDarkMode ? Color.appPrimaryDark : Color.appPrimary), lineWidth: selectedColor == colorName + "_dark" ? 2 : 0)
                                                .frame(width: 48, height: 48)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }

                Spacer()

                Button(action: {
                    let trimmedName = habitName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedName.isEmpty {
                        viewModel.updateHabit(habit, name: trimmedName, color: selectedColor)
                        isPresented = false
                    }
                }) {
                    Text("Save")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(isDarkMode ? .appPrimaryButtonForegroundDark : .appPrimaryButtonForeground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground)
                        )
                }
                .disabled(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.3 : 1.0)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)
        }
        .background(isDarkMode ? Color.appBackgroundDark : Color.appBackground)
    }
}
