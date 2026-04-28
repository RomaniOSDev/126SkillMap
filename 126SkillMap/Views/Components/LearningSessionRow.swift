//
//  LearningSessionRow.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct LearningSessionRow: View {
    let session: LearningSession

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(SkillMapStyle.Gradients.accentVertical)
                .frame(width: 6)
                .padding(.vertical, 10)
                .padding(.leading, 4)
                .shadow(color: Color.skillActive.opacity(0.4), radius: 6, x: 2, y: 0)

            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.skillActive.opacity(0.28),
                                    Color.skillMastered.opacity(0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)

                    Image(systemName: "book.fill")
                        .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
                        .font(.body.weight(.semibold))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.skillName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.skillMastered, .skillMastered.opacity(0.88)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text(formattedDateTime(session.date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 0)

                Text("\(session.duration) min")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(SkillMapStyle.Gradients.accentVertical)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
        }
        .skillCardChrome(cornerRadius: 18)
    }
}
