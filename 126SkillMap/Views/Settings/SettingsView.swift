//
//  SettingsView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    settingsRow(
                        title: "Rate us",
                        subtitle: "Share feedback in the App Store",
                        icon: "star.fill",
                        iconColors: [Color.skillActive, Color.skillMastered.opacity(0.85)]
                    ) {
                        viewModel.rateApp()
                    }

                    settingsRow(
                        title: "Privacy Policy",
                        subtitle: "How we handle your data",
                        icon: "hand.raised.fill",
                        iconColors: [Color.skillMastered, Color.skillActive.opacity(0.8)]
                    ) {
                        viewModel.open(.privacyPolicy)
                    }

                    settingsRow(
                        title: "Terms of Use",
                        subtitle: "Rules for using the app",
                        icon: "doc.text.fill",
                        iconColors: [Color.skillActive.opacity(0.9), Color.skillMastered]
                    ) {
                        viewModel.open(.termsOfUse)
                    }
                } header: {
                    Text("Support & legal")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                        .textCase(nil)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .skillScreenBackdrop()
            .navigationTitle("Settings")
            .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func settingsRow(
        title: String,
        subtitle: String,
        icon: String,
        iconColors: [Color],
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    (iconColors.first ?? .skillActive).opacity(0.26),
                                    (iconColors.last ?? .skillMastered).opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)

                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: iconColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.skillMastered)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.skillActive.opacity(0.6))
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
}
