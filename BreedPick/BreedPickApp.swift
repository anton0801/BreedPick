//
//  BreedPickApp.swift
//  BreedPick
//
//  App entry point. Injects the app-wide AppViewModel and shows the flow
//  coordinator (Splash → Onboarding → Main). No accounts, all local.
//

import SwiftUI

@main
struct BreedPickApp: App {
    @StateObject private var app = AppViewModel()

    init() {
        // Refresh notification authorization state at launch.
        NotificationManager.shared.refreshStatus()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .accentColor(BPColor.primary)
        }
    }
}
