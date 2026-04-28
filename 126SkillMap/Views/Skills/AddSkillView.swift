//
//  AddSkillView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct AddSkillView: View {
    @ObservedObject var viewModel: SkillMapViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: SkillCategory = .programming
    @State private var descriptionText = ""
    @State private var currentLevel: SkillLevel = .beginner
    @State private var targetLevel: SkillLevel = .intermediate
    @State private var hoursSpent = 0
    @State private var targetHours = 50
    @State private var startDate = Date()
    @State private var targetDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @State private var isFavorite = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Skill name", text: $name)
                        .foregroundColor(.skillMastered)

                    Picker("Category", selection: $category) {
                        ForEach(SkillCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }

                    TextEditor(text: $descriptionText)
                        .frame(height: 80)
                        .foregroundColor(.skillMastered)
                }

                Section(header: Text("Levels").foregroundColor(.gray)) {
                    Picker("Current level", selection: $currentLevel) {
                        ForEach(SkillLevel.allCases, id: \.self) { level in
                            Text(level.description).tag(level)
                        }
                    }

                    Picker("Target level", selection: $targetLevel) {
                        ForEach(SkillLevel.allCases, id: \.self) { level in
                            Text(level.description).tag(level)
                        }
                    }
                }

                Section(header: Text("Time").foregroundColor(.gray)) {
                    HStack {
                        Text("Hours spent")
                        Spacer()
                        Stepper("\(hoursSpent)", value: $hoursSpent, in: 0...1000, step: 5)
                            .foregroundColor(.skillActive)
                    }

                    HStack {
                        Text("Target hours")
                        Spacer()
                        Stepper("\(targetHours)", value: $targetHours, in: 0...2000, step: 10)
                            .foregroundColor(.skillActive)
                    }

                    DatePicker("Start date", selection: $startDate, displayedComponents: .date)

                    DatePicker("Target date", selection: $targetDate, displayedComponents: .date)
                }

                Section {
                    Toggle("Add to favorites", isOn: $isFavorite)
                        .tint(.skillActive)
                }
            }
            .foregroundColor(.skillMastered)
            .scrollContentBackground(.hidden)
            .skillFormBackdrop()
            .navigationTitle("New skill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.skillBackground.opacity(0.94), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.skillActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .skillActive)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .tint(.skillActive)
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let desc = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
        let skill = Skill(
            id: UUID(),
            name: trimmed,
            category: category,
            level: currentLevel,
            targetLevel: targetLevel,
            description: desc.isEmpty ? nil : desc,
            resources: [],
            certificates: [],
            hoursSpent: hoursSpent,
            targetHours: targetHours,
            startDate: startDate,
            targetDate: targetDate,
            isFavorite: isFavorite,
            createdAt: Date()
        )
        viewModel.addSkill(skill)
        dismiss()
    }
}
