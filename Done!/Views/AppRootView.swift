//
//  AppRootView.swift
//  Done!
//
//  Root view that handles splash screen transition
//

import SwiftUI

struct AppRootView: View {
    @EnvironmentObject var darkModeManager: DarkModeManager
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            if showContent {
                ContentView()
                    .transition(.opacity)
            } else {
                SplashView(showContent: $showContent)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showContent)
    }
}

