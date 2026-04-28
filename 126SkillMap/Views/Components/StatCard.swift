//
//  StatCard.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.28), color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [color, color.opacity(0.75)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .font(.body.weight(.semibold))
                }

                Text(title)
                    .foregroundColor(.secondary)
                    .font(.caption.weight(.medium))
            }

            Text(value)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.skillMastered, .skillMastered.opacity(0.82)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .font(.title2.weight(.bold))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skillCardChrome(cornerRadius: 18)
    }
}
