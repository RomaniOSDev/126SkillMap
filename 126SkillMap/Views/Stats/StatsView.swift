//
//  StatsView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: SkillMapViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 18) {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        StatCard(
                            title: "Total skills",
                            value: "\(viewModel.totalSkills)",
                            icon: "list.bullet",
                            color: .skillMastered
                        )

                        StatCard(
                            title: "Mastered",
                            value: "\(viewModel.masteredSkills)",
                            icon: "checkmark.seal.fill",
                            color: .skillActive
                        )

                        StatCard(
                            title: "Certificates",
                            value: "\(viewModel.totalCertificates)",
                            icon: "doc.text.fill",
                            color: .skillMastered
                        )

                        StatCard(
                            title: "Learning hours",
                            value: "\(viewModel.totalLearningHours)",
                            icon: "clock.fill",
                            color: .skillActive
                        )
                    }
                    .padding(.horizontal, 16)

                    statsSectionCard(title: "Learning trend") {
                        if viewModel.monthlyHours.isEmpty {
                            Text("Log sessions to see monthly hours.")
                                .font(.caption.weight(.medium))
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            Chart {
                                ForEach(viewModel.monthlyHours) { data in
                                    BarMark(
                                        x: .value("Month", data.month),
                                        y: .value("Hours", data.hours)
                                    )
                                    .foregroundStyle(SkillMapStyle.Gradients.chartBars)
                                    .cornerRadius(6)
                                }
                            }
                            .frame(height: 168)
                        }
                    }

                    statsSectionCard(title: "Skills by category") {
                        if viewModel.categorySkills.isEmpty {
                            Text("No skills yet.")
                                .font(.caption.weight(.medium))
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.categorySkills) { item in
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        item.color.opacity(0.28),
                                                        item.color.opacity(0.1)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 38, height: 38)

                                        Image(systemName: item.icon)
                                            .foregroundColor(item.color)
                                            .font(.body.weight(.semibold))
                                    }

                                    Text(item.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.skillMastered)

                                    Spacer(minLength: 0)

                                    Text("\(item.count)")
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(SkillMapStyle.Gradients.accentVertical)

                                    Text("skills")
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 8)
                            }
                        }
                    }

                    statsSectionCard(title: "Skill levels") {
                        if viewModel.totalSkills == 0 {
                            Text("No skills yet.")
                                .font(.caption.weight(.medium))
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.levelDistribution) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(item.level.description)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.skillMastered)

                                        Spacer(minLength: 0)

                                        Text("\(item.count)")
                                            .font(.headline.weight(.bold))
                                            .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                                    }

                                    ProgressView(value: Double(item.count) / Double(max(viewModel.totalSkills, 1)))
                                        .tint(.skillActive)
                                        .background(
                                            Capsule()
                                                .fill(Color.skillActive.opacity(0.12))
                                        )
                                        .frame(height: 6)
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }
                    .padding(.bottom, 28)
                }
                .padding(.top, 10)
            }
            .skillScreenBackdrop()
            .navigationTitle("Statistics")
            .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func statsSectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillMastered, .skillMastered.opacity(0.82)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skillCardChrome(cornerRadius: 22)
        .padding(.horizontal, 16)
    }
}
