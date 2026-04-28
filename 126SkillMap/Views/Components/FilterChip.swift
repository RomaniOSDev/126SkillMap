//
//  FilterChip.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(chipBackground)
                .foregroundColor(isSelected ? .white : color)
                .clipShape(Capsule(style: .continuous))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    color.opacity(isSelected ? 0.3 : 0.55),
                                    Color.skillMastered.opacity(isSelected ? 0.2 : 0.35)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isSelected ? 0 : 1.2
                        )
                )
                .shadow(color: Color.black.opacity(isSelected ? 0.12 : 0.06), radius: isSelected ? 10 : 4, x: 0, y: isSelected ? 6 : 2)
                .shadow(color: color.opacity(isSelected ? 0.35 : 0.12), radius: isSelected ? 14 : 6, x: 0, y: isSelected ? 8 : 3)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var chipBackground: some View {
        if isSelected {
            SkillMapStyle.Gradients.accentHorizontal
        } else {
            LinearGradient(
                colors: [
                    Color.white,
                    Color.skillBackground.opacity(0.65)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}
