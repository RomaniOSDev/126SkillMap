//
//  HomeView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SkillMapViewModel
    @Binding var selectedTab: Int

    @State private var showAddSkill = false
    @State private var showAddSession = false
    @State private var selectedSkill: Skill?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        headerBlock

                        quickActionsRow

                        if viewModel.skills.isEmpty {
                            emptyStateCard
                        } else {
                            metricsGrid

                            if let focus = viewModel.nextSkillToFocus {
                                focusCard(skill: focus)
                            }

                            if !viewModel.homeFavoriteSkills.isEmpty {
                                favoritesSection
                            }

                            categorySection

                            if viewModel.inProgressSkillsList.isEmpty {
                                allCompleteHint
                            } else {
                                activeLearningSection
                            }
                        }

                        Spacer(minLength: 88)
                    }
                    .padding(.top, 4)
                }
                .skillScreenBackdrop()

                addSkillFloatingButton
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showAddSkill) {
                AddSkillView(viewModel: viewModel)
            }
            .sheet(isPresented: $showAddSession) {
                AddLearningSessionView(viewModel: viewModel)
            }
            .sheet(item: $selectedSkill) { skill in
                NavigationStack {
                    SkillDetailView(viewModel: viewModel, skillId: skill.id, showsCloseButton: true)
                }
            }
            .refreshable {
                try? await Task.sleep(nanoseconds: 250_000_000)
                await MainActor.run {
                    viewModel.loadFromUserDefaults()
                }
            }
        }
    }

    // MARK: - Header

    private var headerBlock: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(timeBasedGreeting)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.skillMastered, .skillMastered.opacity(0.78)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(todaySubtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if !viewModel.skills.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.skillActive)
                        Text(todayLearningLine)
                            .font(.caption)
                            .foregroundColor(.skillMastered.opacity(0.85))
                    }
                    .padding(.top, 4)
                }
            }

            Spacer(minLength: 8)

            if !viewModel.skills.isEmpty {
                PortfolioRingView(progress: viewModel.portfolioAverageProgress)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color.skillActive.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(SkillMapStyle.cardStroke, lineWidth: 1.1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .shadow(color: Color.skillActive.opacity(0.14), radius: 22, x: 0, y: 12)
        .padding(.horizontal, 16)
    }

    private var timeBasedGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hello"
        }
    }

    private var todaySubtitle: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: Date())
    }

    private var todayLearningLine: String {
        let m = viewModel.todaysLearningMinutes
        if m == 0 { return "No sessions logged today yet" }
        if m < 60 { return "\(m) min logged today" }
        let h = m / 60
        let rem = m % 60
        if rem == 0 { return "\(h) h logged today" }
        return String(format: "%d h %d m logged today", h, rem)
    }

    // MARK: - Quick actions

    private var quickActionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                HomeQuickActionButton(
                    title: "Add skill",
                    icon: "plus.circle.fill",
                    tint: .skillActive
                ) {
                    showAddSkill = true
                }

                HomeQuickActionButton(
                    title: "Log session",
                    icon: "clock.badge.checkmark",
                    tint: .skillMastered
                ) {
                    showAddSession = true
                }

                HomeQuickActionButton(
                    title: "All skills",
                    icon: "list.bullet.rectangle",
                    tint: .skillActive
                ) {
                    selectedTab = 1
                }

                HomeQuickActionButton(
                    title: "Insights",
                    icon: "chart.line.uptrend.xyaxis",
                    tint: .skillMastered
                ) {
                    selectedTab = 3
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Empty

    private var emptyStateCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillActive, .skillMastered],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Start your map")
                .font(.title3.weight(.semibold))
                .foregroundColor(.skillMastered)

            Text("Add your first skill to track levels, hours, and resources in one place.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                showAddSkill = true
            } label: {
                Text("Add a skill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(SkillMapStyle.Gradients.accentVertical)
                    .cornerRadius(14)
                    .shadow(color: Color.skillActive.opacity(0.4), radius: 14, x: 0, y: 8)
            }
            .padding(.horizontal, 24)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .skillCardChrome(cornerRadius: 22)
        .padding(.horizontal, 16)
    }

    // MARK: - Metrics

    private var metricsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
            spacing: 12
        ) {
            HomeMetricTile(
                title: "Skills",
                value: "\(viewModel.totalSkills)",
                caption: "in your map",
                icon: "square.grid.2x2.fill",
                accent: .skillMastered
            )

            HomeMetricTile(
                title: "Mastered",
                value: "\(viewModel.masteredSkills)",
                caption: "goals met",
                icon: "checkmark.seal.fill",
                accent: .skillActive
            )

            HomeMetricTile(
                title: "In progress",
                value: "\(viewModel.inProgressSkills)",
                caption: "active paths",
                icon: "arrow.triangle.2.circlepath",
                accent: .skillActive
            )

            HomeMetricTile(
                title: "Hours",
                value: "\(viewModel.totalHours)",
                caption: "logged on skills",
                icon: "hourglass",
                accent: .skillMastered
            )
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Focus

    private func focusCard(skill: Skill) -> some View {
        Button {
            selectedSkill = skill
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.skillActive.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: skill.category.icon)
                        .font(.title3)
                        .foregroundColor(skill.category.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Pick up where you left off")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.skillActive)

                    Text(skill.name)
                        .font(.headline)
                        .foregroundColor(.skillMastered)
                        .lineLimit(1)

                    ProgressView(value: skill.progress)
                        .tint(.skillActive)
                        .scaleEffect(x: 1, y: 1.2, anchor: .center)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.skillActive.opacity(0.8))
            }
            .padding(16)
            .skillCardChrome(cornerRadius: 20)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    // MARK: - Favorites

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Favorites", subtitle: "Pinned skills")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.homeFavoriteSkills) { skill in
                        HomeFavoriteStripCard(skill: skill)
                            .onTapGesture { selectedSkill = skill }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Categories

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("By category", subtitle: "Average progress")

            VStack(spacing: 0) {
                ForEach(Array(viewModel.categoryProgress.enumerated()), id: \.element.id) { index, category in
                    HomeCategoryRow(category: category, showDivider: index > 0)
                }
            }
            .padding(.vertical, 8)
            .skillCardChrome(cornerRadius: 22)
            .padding(.horizontal, 16)
        }
    }

    private var allCompleteHint: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title2)
                .foregroundColor(.skillActive)
            VStack(alignment: .leading, spacing: 4) {
                Text("Nice work")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.skillMastered)
                Text("All tracked skills look complete. Add a new skill or edit targets to keep growing.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skillCardChrome(cornerRadius: 20)
        .padding(.horizontal, 16)
    }

    // MARK: - Active learning

    private var activeLearningSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Active learning")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.skillMastered, .skillMastered.opacity(0.82)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("Top momentum")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button("See all") {
                    selectedTab = 1
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.skillActive)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.inProgressSkillsList) { skill in
                        SkillCardView(skill: skill)
                            .onTapGesture { selectedSkill = skill }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - FAB

    private var addSkillFloatingButton: some View {
        Button {
            showAddSkill = true
        } label: {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 56))
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.white, Color.skillActive)
                .shadow(color: Color.skillActive.opacity(0.35), radius: 8, x: 0, y: 4)
        }
        .accessibilityLabel("Add skill")
        .padding(.trailing, 20)
        .padding(.bottom, 12)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillMastered, .skillMastered.opacity(0.82)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Portfolio ring

private struct PortfolioRingView: View {
    let progress: Double

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        ZStack {
            Circle()
                .stroke(Color.skillActive.opacity(0.18), lineWidth: 9)

            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    AngularGradient(
                        colors: [.skillActive, .skillMastered, .skillActive],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 9, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.45), value: clamped)

            VStack(spacing: 0) {
                Text("\(Int(clamped * 100))%")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.skillMastered)
                Text("avg")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: 92, height: 92)
        .shadow(color: Color.skillActive.opacity(0.2), radius: 10, x: 0, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Average portfolio progress \(Int(clamped * 100)) percent")
    }
}

// MARK: - Quick action

private struct HomeQuickActionButton: View {
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.22), tint.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .shadow(color: tint.opacity(0.2), radius: 4, y: 2)
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(
                            LinearGradient(colors: [tint, tint.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                        )
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.skillMastered)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .frame(width: 118, alignment: .leading)
            .skillCardChrome(cornerRadius: 17)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Metric tile

private struct HomeMetricTile: View {
    let title: String
    let value: String
    let caption: String
    let icon: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(accent)
                    .padding(8)
                    .background(accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Spacer()
            }

            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillMastered, .skillMastered.opacity(0.82)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.skillMastered.opacity(0.9))

            Text(caption)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skillCardChrome(cornerRadius: 18)
    }
}

// MARK: - Favorite strip card

private struct HomeFavoriteStripCard: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: skill.category.icon)
                    .foregroundColor(skill.category.color)
                Spacer()
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.skillActive)
            }

            Text(skill.name)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.skillMastered)
                .lineLimit(2)

            Text(skill.category.rawValue)
                .font(.caption2)
                .foregroundColor(.secondary)

            ProgressView(value: skill.progress)
                .tint(.skillActive)
                .scaleEffect(x: 1, y: 1.15, anchor: .center)
        }
        .padding(12)
        .frame(width: 148, alignment: .leading)
        .skillCardChrome(cornerRadius: 17)
    }
}

// MARK: - Category row

private struct HomeCategoryRow: View {
    let category: SkillMapViewModel.CategoryProgress
    let showDivider: Bool

    var body: some View {
        VStack(spacing: 0) {
            if showDivider {
                Divider()
                    .padding(.leading, 52)
            }
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(category.color.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: category.icon)
                        .foregroundColor(category.color)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(category.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.skillMastered)
                        Spacer()
                        Text("\(Int(category.progress * 100))%")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.skillActive)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.skillActive.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    ProgressView(value: category.progress)
                        .tint(category.color)
                        .background(Color.skillActive.opacity(0.08))
                        .scaleEffect(x: 1, y: 1.35, anchor: .center)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }
}
