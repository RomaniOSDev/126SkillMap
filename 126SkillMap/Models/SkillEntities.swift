//
//  SkillEntities.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

struct Skill: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var category: SkillCategory
    var level: SkillLevel
    var targetLevel: SkillLevel
    var description: String?
    var resources: [LearningResource]
    var certificates: [Certificate]
    var hoursSpent: Int
    var targetHours: Int
    var startDate: Date?
    var targetDate: Date?
    var isFavorite: Bool
    let createdAt: Date

    var progress: Double {
        let levelProgress = Double(level.rawValue) / Double(max(targetLevel.rawValue, 1))
        let hoursProgress = targetHours > 0 ? min(Double(hoursSpent) / Double(targetHours), 1.0) : 1.0
        return (levelProgress + hoursProgress) / 2
    }

    var isCompleted: Bool {
        level >= targetLevel && hoursSpent >= targetHours
    }
}

struct LearningResource: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var type: LearningResourceType
    var url: String?
    var completed: Bool
    var notes: String?
    var completedDate: Date?
}

struct Certificate: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var issuer: String
    var date: Date
    var url: String?
    var notes: String?
}

struct LearningGoal: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var targetDate: Date
    var skillIds: [UUID]
    var isCompleted: Bool
    let createdAt: Date
}

struct SkillStat {
    var totalSkills: Int
    var masteredSkills: Int
    var inProgressSkills: Int
    var totalHours: Int
    var certificatesCount: Int
    var averageProgress: Double
}

struct LearningSession: Identifiable, Codable, Hashable {
    let id: UUID
    let skillId: UUID
    let skillName: String
    let date: Date
    var duration: Int
    var notes: String?
}
