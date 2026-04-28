//
//  SkillCategory.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

enum SkillCategory: String, CaseIterable, Codable {
    case programming = "Programming"
    case design = "Design"
    case marketing = "Marketing"
    case management = "Management"
    case languages = "Languages"
    case softSkills = "Soft Skills"
    case analytics = "Analytics"
    case finance = "Finance"
    case other = "Other"

    var icon: String {
        switch self {
        case .programming: return "chevron.left.forwardslash.chevron.right"
        case .design: return "paintpalette"
        case .marketing: return "megaphone"
        case .management: return "person.2"
        case .languages: return "globe"
        case .softSkills: return "heart"
        case .analytics: return "chart.bar"
        case .finance: return "dollarsign.circle"
        case .other: return "folder"
        }
    }

    var color: Color {
        switch self {
        case .programming, .design, .marketing, .languages, .analytics, .other:
            return .skillActive
        case .management, .softSkills, .finance:
            return .skillMastered
        }
    }
}
