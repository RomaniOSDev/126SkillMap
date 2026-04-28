//
//  SkillMapStyle.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI
import UIKit

enum SkillMapStyle {
    enum Gradients {
        static let screen = LinearGradient(
            colors: [
                Color.skillBackground,
                Color(red: 0.93, green: 0.95, blue: 0.99),
                Color.skillActive.opacity(0.1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cardFace = LinearGradient(
            colors: [
                Color.white,
                Color(red: 0.985, green: 0.99, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cardDepth = LinearGradient(
            colors: [
                Color.skillActive.opacity(0.06),
                Color.skillMastered.opacity(0.08)
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        static let accentVertical = LinearGradient(
            colors: [Color.skillActive, Color.skillMastered.opacity(0.95)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let accentHorizontal = LinearGradient(
            colors: [Color.skillActive, Color.skillMastered],
            startPoint: .leading,
            endPoint: .trailing
        )

        static let chartBars = LinearGradient(
            colors: [
                Color.skillActive.opacity(0.95),
                Color.skillMastered.opacity(0.8)
            ],
            startPoint: .bottom,
            endPoint: .top
        )

        static let subtleRow = LinearGradient(
            colors: [
                Color.white.opacity(0.98),
                Color.skillBackground.opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let iconOrb = LinearGradient(
            colors: [
                Color.skillActive.opacity(0.35),
                Color.skillMastered.opacity(0.28)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let cardStroke = LinearGradient(
        colors: [
            Color.white.opacity(0.98),
            Color.skillActive.opacity(0.32),
            Color.skillMastered.opacity(0.22)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.956, green: 0.965, blue: 0.980, alpha: 1)
        appearance.shadowColor = UIColor(red: 0.082, green: 0.196, blue: 0.329, alpha: 0.14)

        let normal = appearance.stackedLayoutAppearance.normal
        normal.iconColor = UIColor.systemGray
        normal.titleTextAttributes = [.foregroundColor: UIColor.systemGray]

        let selected = appearance.stackedLayoutAppearance.selected
        selected.iconColor = UIColor(red: 0.290, green: 0.569, blue: 0.839, alpha: 1)
        selected.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.082, green: 0.196, blue: 0.329, alpha: 1)
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

extension View {
    func skillScreenBackdrop() -> some View {
        background(SkillMapStyle.Gradients.screen.ignoresSafeArea())
    }

    func skillFormBackdrop() -> some View {
        background(SkillMapStyle.Gradients.screen.ignoresSafeArea())
    }

    /// Raised card: gradient body, luminous rim, stacked soft shadows.
    func skillCardChrome(cornerRadius: CGFloat = 18) -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(SkillMapStyle.Gradients.cardFace)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(SkillMapStyle.Gradients.cardDepth)
                        .opacity(0.4)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(SkillMapStyle.cardStroke, lineWidth: 1.15)
                }
            )
            .shadow(color: Color.black.opacity(0.04), radius: 1, x: 0, y: 1)
            .shadow(color: Color.black.opacity(0.07), radius: 10, x: 0, y: 6)
            .shadow(color: Color.skillActive.opacity(0.16), radius: 24, x: 0, y: 14)
            .shadow(color: Color.skillMastered.opacity(0.09), radius: 10, x: 0, y: 6)
    }

    /// Softer chrome for nested / dense rows.
    func skillInsetChrome(cornerRadius: CGFloat = 16) -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(SkillMapStyle.Gradients.subtleRow)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(SkillMapStyle.cardStroke.opacity(0.85), lineWidth: 1)
                }
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            .shadow(color: Color.skillMastered.opacity(0.08), radius: 14, x: 0, y: 8)
    }
}

/// List row background with inset “card” and depth.
struct SkillMapListRowChrome: View {
    var cornerRadius: CGFloat

    init(cornerRadius: CGFloat = 18) {
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(SkillMapStyle.Gradients.cardFace)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(SkillMapStyle.cardStroke, lineWidth: 1.05)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            .shadow(color: Color.skillActive.opacity(0.12), radius: 16, x: 0, y: 10)
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
    }
}
