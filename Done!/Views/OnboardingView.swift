//
//  OnboardingView.swift
//  Done!
//
//  Clean onboarding experience
//

import SwiftUI
import UIKit

struct OnboardingView: View {
    @Environment(\.isDarkMode) var isDarkMode
    @EnvironmentObject private var darkModeManager: DarkModeManager
    @Binding var showOnboarding: Bool
    @State private var currentPage = 0
    @State private var animateElements = false

    var body: some View {
        ZStack {
            // Fixed background color
            Color(red: 0.996, green: 0.996, blue: 0.996) // #fefefe
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    
                    if currentPage < 2 {
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                showOnboarding = false
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                                .padding()
                        }
                    }
                }
                .padding(.top, 10)
                
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    OnboardingPage1(animateElements: $animateElements)
                        .tag(0)
                    
                    OnboardingPage2()
                        .tag(1)
                    
                    OnboardingPage3(showOnboarding: $showOnboarding)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(currentPage == index ? (isDarkMode ? Color.appPrimaryDark : Color.appPrimary) : (isDarkMode ? Color.appSecondaryDark : Color.appSecondary).opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(currentPage == index ? 1.2 : 1)
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentPage)
                    }
                }
                .padding(.bottom, 50)
                
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateElements = true
            }
        }
    }
}

struct OnboardingPage1: View {
    @Binding var animateElements: Bool
    @Environment(\.isDarkMode) var isDarkMode
    
    var body: some View {
        VStack(spacing: 40) {
            // Visual grid preview
            VStack(spacing: 12) {
                ForEach(0..<3) { row in
                    HStack(spacing: 6) {
                        ForEach(0..<7) { col in
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color.green.opacity(Double.random(in: 0.2...1.0)))
                                .frame(width: 24, height: 24)
                                .opacity(animateElements ? 1 : 0)
                                .scaleEffect(animateElements ? 1 : 0.8)
                                .animation(
                                    .spring(response: 0.4, dampingFraction: 0.7)
                                    .delay(Double(row * 7 + col) * 0.02),
                                    value: animateElements
                                )
                        }
                    }
                }
            }
            .padding(40)
            .background(Color(.systemGray6).opacity(0.5))
            .cornerRadius(20)
            
            VStack(spacing: 16) {
                Text("Visual Progress")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                
                Text("Watch your habits grow into\nbeautiful patterns over time")
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 40)
    }
}

struct OnboardingPage2: View {
    @State private var tapCount = 0
    @Environment(\.isDarkMode) var isDarkMode
    
    var body: some View {
        VStack(spacing: 40) {
            // Interactive demo
            VStack(spacing: 20) {
                Text("Morning Routine")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                
                HStack(spacing: 6) {
                    ForEach(0..<7) { index in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(index < tapCount ? Color.blue : Color(.systemGray6))
                            .frame(width: 36, height: 36)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    if index == tapCount {
                                        tapCount += 1
                                    } else if index < tapCount {
                                        tapCount = index
                                    }
                                }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }
                    }
                }
                
                Text("Tap to complete →")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
            }
            .padding(40)
            .background(Color(.systemGray6).opacity(0.5))
            .cornerRadius(20)
            
            VStack(spacing: 16) {
                Text("One Tap")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                
                Text("Mark habits complete with\na single, satisfying tap")
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 40)
    }
}

struct OnboardingPage3: View {
    @Binding var showOnboarding: Bool
    @State private var buttonPressed = false
    @Environment(\.isDarkMode) var isDarkMode

    var body: some View {
        VStack(spacing: 40) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 16) {
                Text("Ready to Begin")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                
                Text("Build consistency,\none day at a time")
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appSecondaryDark : Color.appSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                buttonPressed = true
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showOnboarding = false
                    }
                }
            }) {
                Text("Get Started")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(isDarkMode ? Color.appPrimaryButtonForegroundDark : Color.appPrimaryButtonForeground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(isDarkMode ? Color.appPrimaryButtonBackgroundDark : Color.appPrimaryButtonBackground)
                    .cornerRadius(14)
                    .scaleEffect(buttonPressed ? 0.95 : 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: buttonPressed)
            }
            .padding(.horizontal, 40)
        }
        .padding(.horizontal, 20)
    }
}
