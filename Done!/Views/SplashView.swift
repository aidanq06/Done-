//
//  SplashView.swift
//  Done!
//
//  Minimal splash screen with app icon and name
//

import SwiftUI

struct SplashView: View {
    @Binding var showContent: Bool
    @State private var iconScale: CGFloat = 0.5
    @State private var iconOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @Environment(\.isDarkMode) var isDarkMode
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // App Icon
                Image("Done")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .cornerRadius(26)
                    .scaleEffect(iconScale)
                    .opacity(iconOpacity)
                
                // App Name
                Text("Done!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .opacity(textOpacity)
            }
        }
        .onAppear {
            // Smooth entrance animation
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                iconScale = 1.0
                iconOpacity = 1.0
            }
            
            // Text appears slightly after icon
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeIn(duration: 0.4)) {
                    textOpacity = 1.0
                }
            }
            
            // Transition to main content after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    showContent = true
                }
            }
        }
    }
}

