//
//  SkillDetailRow.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct SkillDetailRow: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    skill.category.color.opacity(0.3),
                                    skill.category.color.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                        .shadow(color: skill.category.color.opacity(0.22), radius: 8, x: 0, y: 4)

                    Image(systemName: skill.category.icon)
                        .foregroundColor(skill.category.color)
                        .font(.title2.weight(.medium))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(skill.name)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.skillMastered, .skillMastered.opacity(0.88)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        if skill.isFavorite {
                            Image(systemName: "star.fill")
                                .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                                .font(.caption)
                                .shadow(color: Color.skillActive.opacity(0.3), radius: 3, y: 1)
                        }

                        if skill.isCompleted {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                                .font(.caption)
                        }
                    }

                    Text(skill.category.rawValue)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 0)

                Text(skill.level.description)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.skillActive.opacity(0.14))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(Color.skillActive.opacity(0.35), lineWidth: 1)
                            )
                    )
                    .foregroundColor(.skillActive)
            }

            HStack {
                Label("\(skill.hoursSpent)/\(skill.targetHours) h", systemImage: "clock")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)

                Spacer()

                Text("Progress: \(Int(skill.progress * 100))%")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.skillActive)
            }

            ProgressView(value: skill.progress)
                .tint(.skillActive)
                .background(
                    Capsule()
                        .fill(Color.skillActive.opacity(0.12))
                )
                .frame(height: 8)
                .scaleEffect(y: 1.25)
        }
        .padding(16)
        .skillCardChrome(cornerRadius: 20)
    }
}
