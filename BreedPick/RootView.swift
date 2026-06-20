//
//  RootView.swift
//  BreedPick
//
//  Flow coordinator: Splash → (first launch) Onboarding → Main tabs.
//  Owns the theme (preferredColorScheme) and the global toast overlay, and
//  hosts the custom themed tab bar.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var app: AppViewModel
    @AppStorage("hasCompletedOnboarding") private var onboarded = false
    @AppStorage("themeMode") private var themeRaw = ThemeMode.system.rawValue

    enum Phase { case splash, onboarding, main }
    @State private var phase: Phase = .splash

    private var theme: ThemeMode { ThemeMode(rawValue: themeRaw) ?? .system }

    var body: some View {
        ZStack {
            switch phase {
            case .splash:
                LaunchView {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        phase = onboarded ? .main : .onboarding
                    }
                }
                .transition(.opacity)
            case .onboarding:
                OnboardingView {
                    onboarded = true
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { phase = .main }
                }
                .transition(.opacity)
            case .main:
                MainTabView()
                    .transition(.opacity)
            }

            // Global toast
            VStack {
                if let toast = app.toast { ToastView(toast: toast) }
                Spacer()
            }
            .padding(.top, 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: app.toast)
            .allowsHitTesting(false)
        }
        .preferredColorScheme(theme.colorScheme)
    }
}

// MARK: - Toast

struct ToastView: View {
    let toast: ToastMessage
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: toast.glyph).font(.system(size: 15, weight: .bold))
            Text(toast.text).font(.bpMono(14)).lineLimit(2)
        }
        .foregroundColor(.white)
        .padding(.vertical, 11).padding(.horizontal, 16)
        .background(Capsule().fill(toast.color))
        .shadow(color: toast.color.opacity(0.4), radius: 10, y: 4)
        .padding(.horizontal, 24)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// MARK: - Main tabs

struct MainTabView: View {
    @EnvironmentObject var app: AppViewModel

    private let tabs: [(title: String, icon: String)] = [
        ("Goals", "slider.horizontal.3"),
        ("Breeds", "list.bullet"),
        ("Compare", "arrow.left.arrow.right"),
        ("Shortlist", "heart.fill"),
        ("Reports", "doc.text.fill")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            BPColor.bg.ignoresSafeArea()

            Group {
                switch app.selectedTab {
                case 0: GoalsTab()
                case 1: BreedsTab()
                case 2: CompareTab()
                case 3: ShortlistTab()
                default: ReportsTab()
                }
            }
            .padding(.bottom, 64)

            BPTabBar(selected: $app.selectedTab, tabs: tabs)
        }
        .sheet(isPresented: $app.showSettings) {
            SettingsView().environmentObject(app)
        }
    }
}

// MARK: - Custom tab bar

struct BPTabBar: View {
    @Binding var selected: Int
    let tabs: [(title: String, icon: String)]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button {
                    Haptics.tap(.soft)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { selected = i }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tabs[i].icon)
                            .font(.system(size: 17, weight: .semibold))
                            .scaleEffect(selected == i ? 1.12 : 1)
                        Text(tabs[i].title).font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(selected == i ? BPColor.primaryActive : BPColor.textMute)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        ZStack {
                            if selected == i {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(BPColor.primary.opacity(0.14))
                                    .matchedGeometryEffect(id: "tab", in: ns)
                            }
                        }
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(BPColor.card)
                .shadow(color: BPColor.shadow, radius: 12, y: -2)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(BPColor.border, lineWidth: 1))
        .padding(.horizontal, 14)
        .padding(.bottom, 6)
    }

    @Namespace private var ns
}

// MARK: - Shared nav-bar settings gear

struct SettingsGear: View {
    @EnvironmentObject var app: AppViewModel
    var body: some View {
        Button { app.showSettings = true } label: {
            Image(systemName: "gear")
                .foregroundColor(BPColor.primary)
        }
    }
}
