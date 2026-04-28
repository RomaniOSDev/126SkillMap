//
//  SkillsListView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct SkillsListView: View {
    @ObservedObject var viewModel: SkillMapViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        FilterChip(title: "All", isSelected: viewModel.selectedFilter == nil, color: .skillActive) {
                            viewModel.selectedFilter = nil
                        }
                        FilterChip(title: "Active", isSelected: viewModel.selectedFilter == .active, color: .skillActive) {
                            viewModel.selectedFilter = .active
                        }
                        FilterChip(title: "Mastered", isSelected: viewModel.selectedFilter == .mastered, color: .skillActive) {
                            viewModel.selectedFilter = .mastered
                        }
                        FilterChip(title: "Favorites", isSelected: viewModel.selectedFilter == .favorites, color: .skillActive) {
                            viewModel.selectedFilter = .favorites
                        }
                    }
                    .padding(14)
                }
                .skillCardChrome(cornerRadius: 20)
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 12)

                List {
                    ForEach(viewModel.filteredSkills) { skill in
                        NavigationLink {
                            SkillDetailView(viewModel: viewModel, skillId: skill.id, showsCloseButton: false)
                        } label: {
                            SkillDetailRow(skill: skill)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                viewModel.deleteSkill(skill)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                viewModel.toggleFavorite(skill)
                            } label: {
                                Label("Favorite", systemImage: "star")
                            }
                            .tint(.skillActive)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .skillScreenBackdrop()
            .navigationTitle("My skills")
            .toolbarBackground(Color.skillBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}
