//
//  SkillLevel.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

enum SkillLevel: Int, CaseIterable, Codable, Comparable {
    static func < (lhs: SkillLevel, rhs: SkillLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    case beginner = 1
    case intermediate = 2
    case advanced = 3
    case expert = 4
    case master = 5

    var description: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .expert: return "Expert"
        case .master: return "Master"
        }
    }

    var shortDescription: String {
        switch self {
        case .beginner: return "Beg"
        case .intermediate: return "Int"
        case .advanced: return "Adv"
        case .expert: return "Exp"
        case .master: return "Mst"
        }
    }

    var progressValue: Double {
        Double(rawValue) / 5.0
    }
}
