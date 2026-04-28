//
//  AddLearningSessionView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct AddLearningSessionView: View {
    @ObservedObject var viewModel: SkillMapViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var selectedIndex = 0
    @State private var date = Date()
    @State private var durationMinutes = 60
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if viewModel.skills.isEmpty {
                        Text("Add a skill first to log a session.")
                            .foregroundColor(.gray)
                    } else {
                        Picker("Skill", selection: $selectedIndex) {
                            ForEach(viewModel.skills.indices, id: \.self) { index in
                                Text(viewModel.skills[index].name).tag(index)
                            }
                        }
                    }

                    DatePicker("Date & time", selection: $date, displayedComponents: [.date, .hourAndMinute])

                    Stepper("Duration: \(durationMinutes) min", value: $durationMinutes, in: 15...480, step: 15)
                        .foregroundColor(.skillActive)

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                        .foregroundColor(.skillMastered)
                }
            }
            .foregroundColor(.skillMastered)
            .scrollContentBackground(.hidden)
            .skillFormBackdrop()
            .navigationTitle("New session")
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
                        .foregroundColor(viewModel.skills.isEmpty ? .gray : .skillActive)
                        .disabled(viewModel.skills.isEmpty)
                }
            }
            .tint(.skillActive)
            .onAppear {
                if selectedIndex >= viewModel.skills.count {
                    selectedIndex = max(0, viewModel.skills.count - 1)
                }
            }
        }
    }

    private func save() {
        guard !viewModel.skills.isEmpty,
              viewModel.skills.indices.contains(selectedIndex) else { return }

        let skill = viewModel.skills[selectedIndex]
        let n = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let session = LearningSession(
            id: UUID(),
            skillId: skill.id,
            skillName: skill.name,
            date: date,
            duration: durationMinutes,
            notes: n.isEmpty ? nil : n
        )
        viewModel.addLearningSession(session)
        dismiss()
    }
}
