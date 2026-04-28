//
//  AddResourceView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct AddResourceView: View {
    @ObservedObject var viewModel: SkillMapViewModel
    let skillId: UUID

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var type: LearningResourceType = .course
    @State private var urlText = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                        .foregroundColor(.skillMastered)

                    Picker("Type", selection: $type) {
                        ForEach(LearningResourceType.allCases, id: \.self) { t in
                            Label(t.rawValue, systemImage: t.icon).tag(t)
                        }
                    }

                    TextField("URL (optional)", text: $urlText)
                        .foregroundColor(.skillMastered)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundColor(.skillMastered)
                }
            }
            .foregroundColor(.skillMastered)
            .scrollContentBackground(.hidden)
            .skillFormBackdrop()
            .navigationTitle("New resource")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.skillBackground.opacity(0.94), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.skillActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .foregroundColor(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .skillActive)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .tint(.skillActive)
        }
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let u = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        let n = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let resource = LearningResource(
            id: UUID(),
            title: trimmed,
            type: type,
            url: u.isEmpty ? nil : u,
            completed: false,
            notes: n.isEmpty ? nil : n,
            completedDate: nil
        )
        viewModel.addResource(to: skillId, resource: resource)
        dismiss()
    }
}
