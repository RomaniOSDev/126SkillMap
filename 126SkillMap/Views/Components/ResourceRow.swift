//
//  ResourceRow.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct ResourceRow: View {
    let resource: LearningResource

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: resource.completed
                                ? [Color.skillActive.opacity(0.28), Color.skillActive.opacity(0.1)]
                                : [Color.skillMastered.opacity(0.22), Color.skillMastered.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)

                Image(systemName: resource.type.icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: resource.completed
                                ? [Color.skillActive, Color.skillActive.opacity(0.75)]
                                : [Color.skillMastered, Color.skillMastered.opacity(0.8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .font(.body.weight(.semibold))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(resource.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(resource.completed ? .secondary : .skillMastered)
                    .strikethrough(resource.completed)

                Text(resource.type.rawValue)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 0)

            if resource.completed {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                    .font(.title3)
                    .shadow(color: Color.skillActive.opacity(0.35), radius: 4, y: 2)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .skillInsetChrome(cornerRadius: 16)
    }
}
