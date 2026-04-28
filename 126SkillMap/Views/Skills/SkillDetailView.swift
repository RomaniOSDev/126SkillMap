//
//  SkillDetailView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct SkillDetailView: View {
    @ObservedObject var viewModel: SkillMapViewModel
    let skillId: UUID
    var showsCloseButton: Bool = false

    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet = false
    @State private var showAddResourceSheet = false
    @State private var showAddCertificateSheet = false
    @State private var showDeleteConfirmation = false

    private var skill: Skill? {
        viewModel.skills.first { $0.id == skillId }
    }

    var body: some View {
        Group {
            if let skill {
                detailContent(skill: skill)
            } else {
                VStack(spacing: 12) {
                    Text("Skill not found")
                        .font(.headline)
                        .foregroundColor(.skillMastered)
                    Text("It may have been deleted.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Button("Close") { dismiss() }
                        .foregroundColor(.skillActive)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .skillScreenBackdrop()
            }
        }
        .skillScreenBackdrop()
        .navigationTitle(skill?.name ?? "Skill")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            if showsCloseButton {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.skillActive)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditSkillView(viewModel: viewModel, skillId: skillId)
        }
        .sheet(isPresented: $showAddResourceSheet) {
            AddResourceView(viewModel: viewModel, skillId: skillId)
        }
        .sheet(isPresented: $showAddCertificateSheet) {
            AddCertificateView(viewModel: viewModel, skillId: skillId)
        }
        .alert("Delete skill?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let s = viewModel.skills.first(where: { $0.id == skillId }) {
                    viewModel.deleteSkill(s)
                    dismiss()
                }
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    @ViewBuilder
    private func detailContent(skill: Skill) -> some View {
        List {
            Section {
                headerBlock(skill: skill)
            }
            .listRowBackground(SkillMapListRowChrome(cornerRadius: 20))

            Section {
                progressBlock(skill: skill)
            }
            .listRowBackground(SkillMapListRowChrome(cornerRadius: 20))

            Section {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    InfoBox(
                        title: "Current level",
                        value: skill.level.description,
                        icon: "arrow.up.circle",
                        color: .skillActive
                    )
                    InfoBox(
                        title: "Target level",
                        value: skill.targetLevel.description,
                        icon: "target",
                        color: .skillMastered
                    )
                    InfoBox(
                        title: "Hours spent",
                        value: "\(skill.hoursSpent)",
                        icon: "clock.fill",
                        color: .skillActive
                    )
                    InfoBox(
                        title: "Target hours",
                        value: "\(skill.targetHours)",
                        icon: "hourglass",
                        color: .skillMastered
                    )
                }
                .padding(.vertical, 4)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))

            Section {
                Text("Learning resources")
                    .font(.headline)
                    .foregroundColor(.skillMastered)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 4, trailing: 16))

                ForEach(skill.resources) { resource in
                    ResourceRow(resource: resource)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                viewModel.deleteResource(resource, from: skillId)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                viewModel.toggleResourceCompletion(resource, from: skillId)
                            } label: {
                                Label(
                                    resource.completed ? "Mark incomplete" : "Complete",
                                    systemImage: "checkmark"
                                )
                            }
                            .tint(.skillActive)
                        }
                }

                Button("Add resource") {
                    showAddResourceSheet = true
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.skillActive)
                .listRowBackground(SkillMapListRowChrome(cornerRadius: 16))
            }

            Section {
                Text("Certificates")
                    .font(.headline)
                    .foregroundColor(.skillMastered)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 4, trailing: 16))

                ForEach(skill.certificates) { cert in
                    CertificateRow(certificate: cert)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.deleteCertificate(cert, from: skillId)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }

                Button("Add certificate") {
                    showAddCertificateSheet = true
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.skillActive)
                .listRowBackground(SkillMapListRowChrome(cornerRadius: 16))
            }

            Section {
                HStack(spacing: 12) {
                    Button("Edit") {
                        showEditSheet = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(SkillMapStyle.Gradients.accentVertical)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                    .shadow(color: Color.skillActive.opacity(0.38), radius: 12, x: 0, y: 6)

                    Button("Delete") {
                        showDeleteConfirmation = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.skillBackground.opacity(0.6)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(SkillMapStyle.cardStroke, lineWidth: 1.5)
                    )
                    .foregroundColor(.skillActive)
                    .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
                }
                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(SkillMapStyle.Gradients.screen)
    }

    @ViewBuilder
    private func headerBlock(skill: Skill) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    skill.category.color.opacity(0.28),
                                    skill.category.color.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: skill.category.color.opacity(0.25), radius: 10, x: 0, y: 5)

                    Image(systemName: skill.category.icon)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [skill.category.color, skill.category.color.opacity(0.75)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .font(.title)
                }

                VStack(alignment: .leading) {
                    Text(skill.name)
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.skillMastered, .skillMastered.opacity(0.82)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text(skill.category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                if skill.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                        .font(.title2)
                        .shadow(color: Color.skillActive.opacity(0.35), radius: 4, y: 2)
                }
            }

            if let description = skill.description, !description.isEmpty {
                Text(description)
                    .foregroundColor(.skillMastered)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private func progressBlock(skill: Skill) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Overall progress")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.skillMastered, .skillMastered.opacity(0.82)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Spacer()

                Text("\(Int(skill.progress * 100))%")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
            }

            ProgressView(value: skill.progress)
                .tint(.skillActive)
                .background(
                    Capsule()
                        .fill(Color.skillActive.opacity(0.14))
                )
                .frame(height: 8)
                .scaleEffect(y: 2)
        }
        .padding(.vertical, 8)
    }
}
