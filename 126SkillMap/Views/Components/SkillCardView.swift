//
//  SkillCardView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct SkillCardView: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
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
                        .frame(width: 40, height: 40)
                    Image(systemName: skill.category.icon)
                        .foregroundColor(skill.category.color)
                        .font(.body.weight(.semibold))
                }

                Spacer(minLength: 0)

                if skill.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                        .font(.title3)
                        .shadow(color: Color.skillActive.opacity(0.35), radius: 4, y: 2)
                }
            }

            Text(skill.name)
                .font(.headline.weight(.semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillMastered, .skillMastered.opacity(0.88)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .lineLimit(2)

            Text(skill.category.rawValue)
                .font(.caption.weight(.medium))
                .foregroundColor(.skillActive.opacity(0.95))

            HStack {
                Text("Level:")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(skill.level.description)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.skillActive)
            }

            ProgressView(value: skill.progress)
                .tint(.skillActive)
                .background(
                    Capsule()
                        .fill(Color.skillActive.opacity(0.12))
                )
                .frame(height: 6)

            Text("\(skill.hoursSpent)/\(skill.targetHours) h")
                .font(.caption2.weight(.medium))
                .foregroundColor(.secondary)
        }
        .padding(14)
        .frame(width: 172, alignment: .leading)
        .skillCardChrome(cornerRadius: 18)
    }
}
