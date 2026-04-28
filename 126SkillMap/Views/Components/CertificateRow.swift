//
//  CertificateRow.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct CertificateRow: View {
    let certificate: Certificate

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(SkillMapStyle.Gradients.accentVertical)
                .frame(width: 5)
                .shadow(color: Color.skillActive.opacity(0.35), radius: 4, x: 0, y: 2)

            VStack(alignment: .leading, spacing: 6) {
                Text(certificate.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.skillMastered, .skillMastered.opacity(0.88)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(certificate.issuer)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)

                Text(formattedDate(certificate.date))
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.skillActive)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .skillInsetChrome(cornerRadius: 16)
    }
}
