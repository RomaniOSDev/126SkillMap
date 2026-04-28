//
//  OnboardingView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var page = 0
    private let totalPages = 3

    var body: some View {
        ZStack(alignment: .topTrailing) {
            SkillMapStyle.Gradients.screen
                .ignoresSafeArea()

            TabView(selection: $page) {
                OnboardingPage(
                    icon: "square.grid.2x2.fill",
                    title: "Map your skills",
                    message: "Add skills, pick categories, and define target levels. Your overview updates as you improve.",
                    page: $page,
                    totalPages: totalPages,
                    onFinish: onComplete
                )
                .tag(0)

                OnboardingPage(
                    icon: "clock.badge.checkmark.fill",
                    title: "Log real practice",
                    message: "Record learning sessions and hours. The calendar helps you spot streaks and stay consistent.",
                    page: $page,
                    totalPages: totalPages,
                    onFinish: onComplete
                )
                .tag(1)

                OnboardingPage(
                    icon: "chart.bar.doc.horizontal.fill",
                    title: "Watch your growth",
                    message: "Browse resources, certificates, and statistics to see how far you have come over time.",
                    page: $page,
                    totalPages: totalPages,
                    onFinish: onComplete
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .tint(.skillActive)
            .indexViewStyle(.page(backgroundDisplayMode: .interactive))

            Button("Skip") {
                onComplete()
            }
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.skillActive)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.85))
                    .shadow(color: Color.skillMastered.opacity(0.12), radius: 8, x: 0, y: 4)
            )
            .padding(.top, 12)
            .padding(.trailing, 16)
        }
    }
}

// MARK: - Page

private struct OnboardingPage: View {
    let icon: String
    let title: String
    let message: String
    @Binding var page: Int
    let totalPages: Int
    let onFinish: () -> Void

    private var isLast: Bool { page == totalPages - 1 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 56)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.skillActive.opacity(0.35),
                                Color.skillMastered.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)
                    .shadow(color: Color.skillActive.opacity(0.25), radius: 24, x: 0, y: 12)

                Image(systemName: icon)
                    .font(.system(size: 64, weight: .medium))
                    .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                    .shadow(color: Color.skillActive.opacity(0.35), radius: 12, x: 0, y: 6)
            }
            .padding(.bottom, 28)

            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.skillMastered, .skillMastered.opacity(0.82)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(message)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(22)
            .skillCardChrome(cornerRadius: 22)
            .padding(.horizontal, 24)

            Spacer(minLength: 24)

            Button(action: advance) {
                Text(isLast ? "Get started" : "Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(SkillMapStyle.Gradients.accentVertical)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.skillActive.opacity(0.4), radius: 16, x: 0, y: 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 36)
        }
    }

    private func advance() {
        if isLast {
            onFinish()
        } else {
            withAnimation(.easeInOut(duration: 0.28)) {
                page += 1
            }
        }
    }
}

#Preview("Onboarding") {
    OnboardingView(onComplete: {})
}
