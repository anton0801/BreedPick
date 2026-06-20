//
//  LaunchView.swift
//  BreedPick
//
//  Thematic splash: a hen sits at the centre while concentric "priority dials"
//  (rings of breed dots) assemble around her; one ring rotates and matching
//  breeds light up green. Three simultaneous animated layers, a single
//  coordinator timer, and a designed scale-up exit. All loops stop on disappear.
//

import SwiftUI

struct LaunchView: View {
    let onComplete: () -> Void

    // Animation flags
    @State private var isVisible = true
    @State private var glow = false        // layer 1: background glow pulse
    @State private var spin = false        // layer 2: rotating dial
    @State private var showChicken = false // layer 3a
    @State private var showTitle = false   // layer 3b
    @State private var exiting = false

    @State private var timer: Timer?
    @State private var tick = 0

    private let midDots = 12
    private let outerDots = 18

    var body: some View {
        ZStack {
            LinearGradient.warmBackdrop.ignoresSafeArea()

            // Layer 1 — radial glow that breathes
            Circle()
                .fill(RadialGradient(colors: [BPColor.primaryGlow.opacity(0.45), .clear],
                                     center: .center, startRadius: 6, endRadius: 230))
                .scaleEffect(glow ? 1.15 : 0.8)
                .opacity(glow ? 0.9 : 0.5)
                .frame(width: 420, height: 420)

            // Layer 2 — concentric priority dials
            ZStack {
                dialRing(count: outerDots, radius: 150, dotSize: 9, rotate: false)
                    .opacity(showChicken ? 1 : 0)
                dialRing(count: midDots, radius: 110, dotSize: 12, rotate: true)
                    .rotationEffect(.degrees(spin ? 360 : 0))
            }
            .scaleEffect(exiting ? 1.6 : (showChicken ? 1 : 0.6))
            .opacity(exiting ? 0 : 1)

            // Layer 3 — mascot + title
            VStack(spacing: 18) {
                ChickenView(size: 132, bodyColor: BPColor.primary)
                    .scaleEffect(exiting ? 1.5 : (showChicken ? 1 : 0.3))
                    .opacity(exiting ? 0 : (showChicken ? 1 : 0))
                    .rotationEffect(.degrees(showChicken ? 0 : -18))

                VStack(spacing: 6) {
                    Text("Breed Pick")
                        .font(.system(size: 38, weight: .heavy, design: .rounded))
                        .foregroundColor(BPColor.text)
                    Text("Pick the breed that fits your life.")
                        .font(.bpBody(15))
                        .foregroundColor(BPColor.textSoft)
                }
                .opacity(showTitle ? (exiting ? 0 : 1) : 0)
                .offset(y: showTitle ? 0 : 16)
            }
        }
        .onAppear(perform: start)
        .onDisappear(perform: cleanup)
    }

    // MARK: - Dial ring

    private func dialRing(count: Int, radius: CGFloat, dotSize: CGFloat, rotate: Bool) -> some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let isMatch = i % 3 == 0
                Circle()
                    .fill(isMatch ? BPColor.match : BPColor.primary.opacity(0.55))
                    .frame(width: dotSize, height: dotSize)
                    .scaleEffect(isMatch && glow ? 1.5 : 1)
                    .offset(y: -radius)
                    .rotationEffect(.degrees(Double(i) / Double(count) * 360))
            }
        }
    }

    // MARK: - Coordinator

    private func start() {
        isVisible = true
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { glow = true }
        withAnimation(.linear(duration: 9).repeatForever(autoreverses: false)) { spin = true }

        timer?.invalidate()
        tick = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { t in
            tick += 1
            switch tick {
            case 3:  withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) { showChicken = true }
            case 7:  withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { showTitle = true }
            case 13: withAnimation(.easeIn(duration: 0.5)) { exiting = true }
            case 15: t.invalidate(); onComplete()
            default: break
            }
        }
    }

    private func cleanup() {
        timer?.invalidate()
        timer = nil
        isVisible = false
        glow = false; spin = false
        showChicken = false; showTitle = false
    }
}
