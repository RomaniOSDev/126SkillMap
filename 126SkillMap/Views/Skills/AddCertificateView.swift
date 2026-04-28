//
//  AddCertificateView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct AddCertificateView: View {
    @ObservedObject var viewModel: SkillMapViewModel
    let skillId: UUID

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var issuer = ""
    @State private var date = Date()
    @State private var urlText = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Certificate name", text: $name)
                        .foregroundColor(.skillMastered)

                    TextField("Issuer", text: $issuer)
                        .foregroundColor(.skillMastered)

                    DatePicker("Date", selection: $date, displayedComponents: .date)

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
            .navigationTitle("New certificate")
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
                        .foregroundColor(canSave ? .skillActive : .gray)
                        .disabled(!canSave)
                }
            }
            .tint(.skillActive)
        }
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !issuer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func save() {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let i = issuer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty, !i.isEmpty else { return }

        let u = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let certificate = Certificate(
            id: UUID(),
            name: n,
            issuer: i,
            date: date,
            url: u.isEmpty ? nil : u,
            notes: note.isEmpty ? nil : note
        )
        viewModel.addCertificate(to: skillId, certificate: certificate)
        dismiss()
    }
}
