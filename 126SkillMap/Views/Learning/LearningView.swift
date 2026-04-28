//
//  LearningView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct LearningView: View {
    @ObservedObject var viewModel: SkillMapViewModel

    @State private var weekAnchor = Date()
    @State private var showAddSessionSheet = false

    private var weekDays: [Date] {
        let cal = Calendar.current
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekAnchor)) else {
            return []
        }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private func previousWeek() {
        if let d = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: weekAnchor) {
            weekAnchor = d
        }
    }

    private func nextWeek() {
        if let d = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: weekAnchor) {
            weekAnchor = d
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 14) {
                        HStack {
                            Button(action: previousWeek) {
                                Image(systemName: "chevron.left.circle.fill")
                                    .font(.title2)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(Color.skillActive, Color.skillActive.opacity(0.18))
                                    .shadow(color: Color.skillActive.opacity(0.25), radius: 4, y: 2)
                            }

                            Spacer()

                            Text(weekRangeString(for: weekAnchor))
                                .font(.headline.weight(.bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.skillMastered, .skillMastered.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )

                            Spacer()

                            Button(action: nextWeek) {
                                Image(systemName: "chevron.right.circle.fill")
                                    .font(.title2)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(Color.skillActive, Color.skillActive.opacity(0.18))
                                    .shadow(color: Color.skillActive.opacity(0.25), radius: 4, y: 2)
                            }
                        }
                        .padding(.horizontal, 4)

                        HStack {
                            ForEach(weekDays, id: \.timeIntervalSince1970) { date in
                                let hours = viewModel.learningHours(on: date)
                                VStack(spacing: 6) {
                                    Text(formattedDay(date))
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(.secondary)

                                    Text(formattedDayNumber(date))
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.skillMastered, .skillMastered.opacity(0.85)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )

                                    Text("\(hours) h")
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(hours > 0 ? .skillActive : .secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            hours > 0
                                                ? Color.skillActive.opacity(0.1)
                                                : Color.skillBackground.opacity(0.5)
                                        )
                                )
                            }
                        }
                    }
                    .padding(.vertical, 10)
                    .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    .listRowBackground(SkillMapListRowChrome(cornerRadius: 22))
                }

                Section {
                    ForEach(viewModel.recentSessions) { session in
                        LearningSessionRow(session: session)
                            .listRowInsets(EdgeInsets(top: 7, leading: 14, bottom: 7, trailing: 14))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.deleteSession(session)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }

                    Button("Add session") {
                        showAddSessionSheet = true
                    }
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundColor(.white)
                    .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 14, trailing: 14))
                    .listRowBackground(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(SkillMapStyle.Gradients.accentVertical)
                            .shadow(color: Color.skillActive.opacity(0.4), radius: 14, x: 0, y: 8)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                    )
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .skillScreenBackdrop()
            .navigationTitle("Learning")
            .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showAddSessionSheet) {
                AddLearningSessionView(viewModel: viewModel)
            }
        }
    }
}
