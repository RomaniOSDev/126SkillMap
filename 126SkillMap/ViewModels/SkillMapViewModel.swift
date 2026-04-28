//
//  SkillMapViewModel.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Combine
import Foundation
import SwiftUI

final class SkillMapViewModel: ObservableObject {
    @Published var skills: [Skill] = []
    @Published var learningSessions: [LearningSession] = []
    @Published var goals: [LearningGoal] = []

    @Published var selectedFilter: SkillFilter?
    @Published var searchText: String = ""

    enum SkillFilter {
        case active, mastered, favorites
    }

    var totalSkills: Int { skills.count }

    var masteredSkills: Int {
        skills.filter(\.isCompleted).count
    }

    var inProgressSkills: Int {
        skills.filter { !$0.isCompleted }.count
    }

    var totalHours: Int {
        skills.reduce(0) { $0 + $1.hoursSpent }
    }

    var totalCertificates: Int {
        skills.reduce(0) { $0 + $1.certificates.count }
    }

    var totalLearningHours: Int {
        learningSessions.reduce(0) { $0 + $1.duration / 60 }
    }

    var inProgressSkillsList: [Skill] {
        skills.filter { !$0.isCompleted }
            .sorted { $0.progress > $1.progress }
            .prefix(5)
            .map { $0 }
    }

    var filteredSkills: [Skill] {
        var result = skills

        switch selectedFilter {
        case .active:
            result = result.filter { !$0.isCompleted }
        case .mastered:
            result = result.filter(\.isCompleted)
        case .favorites:
            result = result.filter(\.isFavorite)
        case nil:
            break
        }

        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
                    || $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }

        return result.sorted { $0.progress > $1.progress }
    }

    var recentSessions: [LearningSession] {
        Array(learningSessions.sorted { $0.date > $1.date }.prefix(10))
    }

    /// Average of per-skill progress (0...1); 0 when there are no skills.
    var portfolioAverageProgress: Double {
        guard !skills.isEmpty else { return 0 }
        return skills.reduce(0.0) { $0 + $1.progress } / Double(skills.count)
    }

    var homeFavoriteSkills: [Skill] {
        skills.filter(\.isFavorite).sorted { $0.progress > $1.progress }
    }

    var todaysLearningMinutes: Int {
        let calendar = Calendar.current
        return learningSessions
            .filter { calendar.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.duration }
    }

    var nextSkillToFocus: Skill? {
        inProgressSkillsList.first
    }

    struct CategoryProgress: Identifiable {
        let category: SkillCategory
        let name: String
        let icon: String
        let color: Color
        let progress: Double

        var id: SkillCategory { category }
    }

    var categoryProgress: [CategoryProgress] {
        let grouped = Dictionary(grouping: skills, by: \.category)

        return grouped.map { category, skills in
            let avgProgress = skills.reduce(0.0) { $0 + $1.progress } / Double(max(skills.count, 1))
            return CategoryProgress(
                category: category,
                name: category.rawValue,
                icon: category.icon,
                color: category.color,
                progress: avgProgress
            )
        }
        .sorted { $0.progress > $1.progress }
    }

    struct CategorySkillCount: Identifiable {
        let category: SkillCategory
        let name: String
        let icon: String
        let color: Color
        let count: Int

        var id: SkillCategory { category }
    }

    var categorySkills: [CategorySkillCount] {
        let grouped = Dictionary(grouping: skills, by: \.category)

        return grouped.map { category, skills in
            CategorySkillCount(
                category: category,
                name: category.rawValue,
                icon: category.icon,
                color: category.color,
                count: skills.count
            )
        }
        .sorted { $0.count > $1.count }
    }

    struct LevelDistribution: Identifiable {
        let level: SkillLevel
        let count: Int

        var id: Int { level.rawValue }
    }

    var levelDistribution: [LevelDistribution] {
        let grouped = Dictionary(grouping: skills, by: \.level)

        return SkillLevel.allCases.map { level in
            LevelDistribution(level: level, count: grouped[level]?.count ?? 0)
        }
    }

    struct MonthlyHours: Identifiable {
        let id: String
        let month: String
        let hours: Int
        let sortDate: Date
    }

    var monthlyHours: [MonthlyHours] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: learningSessions) { session in
            let components = calendar.dateComponents([.year, .month], from: session.date)
            return calendar.date(from: components) ?? session.date
        }

        return grouped.map { date, sessions in
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM"
            formatter.locale = Locale(identifier: "en_US")
            let totalMinutes = sessions.reduce(0) { $0 + $1.duration }
            let y = calendar.component(.year, from: date)
            let m = calendar.component(.month, from: date)
            let id = String(format: "%04d-%02d", y, m)
            return MonthlyHours(
                id: id,
                month: formatter.string(from: date),
                hours: totalMinutes / 60,
                sortDate: date
            )
        }
        .sorted { $0.sortDate < $1.sortDate }
    }

    func learningHours(on date: Date) -> Int {
        let calendar = Calendar.current
        let minutes = learningSessions
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.duration }
        return minutes / 60
    }

    func addSkill(_ skill: Skill) {
        skills.append(skill)
        saveToUserDefaults()
    }

    func updateSkill(_ skill: Skill) {
        if let index = skills.firstIndex(where: { $0.id == skill.id }) {
            skills[index] = skill
            saveToUserDefaults()
        }
    }

    func deleteSkill(_ skill: Skill) {
        skills.removeAll { $0.id == skill.id }
        learningSessions.removeAll { $0.skillId == skill.id }
        saveToUserDefaults()
    }

    func toggleFavorite(_ skill: Skill) {
        if let index = skills.firstIndex(where: { $0.id == skill.id }) {
            skills[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func addResource(to skillId: UUID, resource: LearningResource) {
        if let index = skills.firstIndex(where: { $0.id == skillId }) {
            skills[index].resources.append(resource)
            saveToUserDefaults()
        }
    }

    func deleteResource(_ resource: LearningResource, from skillId: UUID) {
        if let index = skills.firstIndex(where: { $0.id == skillId }) {
            skills[index].resources.removeAll { $0.id == resource.id }
            saveToUserDefaults()
        }
    }

    func toggleResourceCompletion(_ resource: LearningResource, from skillId: UUID) {
        if let index = skills.firstIndex(where: { $0.id == skillId }),
           let resourceIndex = skills[index].resources.firstIndex(where: { $0.id == resource.id }) {
            skills[index].resources[resourceIndex].completed.toggle()
            if skills[index].resources[resourceIndex].completed {
                skills[index].resources[resourceIndex].completedDate = Date()
            } else {
                skills[index].resources[resourceIndex].completedDate = nil
            }
            saveToUserDefaults()
        }
    }

    func addCertificate(to skillId: UUID, certificate: Certificate) {
        if let index = skills.firstIndex(where: { $0.id == skillId }) {
            skills[index].certificates.append(certificate)
            saveToUserDefaults()
        }
    }

    func deleteCertificate(_ certificate: Certificate, from skillId: UUID) {
        if let index = skills.firstIndex(where: { $0.id == skillId }) {
            skills[index].certificates.removeAll { $0.id == certificate.id }
            saveToUserDefaults()
        }
    }

    func addLearningSession(_ session: LearningSession) {
        learningSessions.append(session)
        if let index = skills.firstIndex(where: { $0.id == session.skillId }) {
            skills[index].hoursSpent += session.duration / 60
        }
        saveToUserDefaults()
    }

    func deleteSession(_ session: LearningSession) {
        if let index = skills.firstIndex(where: { $0.id == session.skillId }) {
            let hours = session.duration / 60
            skills[index].hoursSpent = max(0, skills[index].hoursSpent - hours)
        }
        learningSessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    private let skillsKey = "skillmap_skills"
    private let sessionsKey = "skillmap_sessions"
    private let goalsKey = "skillmap_goals"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(skills) {
            UserDefaults.standard.set(encoded, forKey: skillsKey)
        }
        if let encoded = try? JSONEncoder().encode(learningSessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: skillsKey),
           let decoded = try? JSONDecoder().decode([Skill].self, from: data) {
            skills = decoded
        }

        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([LearningSession].self, from: data) {
            learningSessions = decoded
        }

        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([LearningGoal].self, from: data) {
            goals = decoded
        }

        if skills.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let skill1 = Skill(
            id: UUID(),
            name: "SwiftUI",
            category: .programming,
            level: .intermediate,
            targetLevel: .expert,
            description: "Building iOS apps with SwiftUI",
            resources: [],
            certificates: [],
            hoursSpent: 80,
            targetHours: 200,
            startDate: Date().addingTimeInterval(-86400 * 60),
            targetDate: Date().addingTimeInterval(86400 * 120),
            isFavorite: true,
            createdAt: Date()
        )

        let skill2 = Skill(
            id: UUID(),
            name: "UI/UX Design",
            category: .design,
            level: .beginner,
            targetLevel: .advanced,
            description: "Interface design fundamentals",
            resources: [],
            certificates: [],
            hoursSpent: 15,
            targetHours: 100,
            startDate: Date().addingTimeInterval(-86400 * 30),
            targetDate: Date().addingTimeInterval(86400 * 90),
            isFavorite: false,
            createdAt: Date()
        )

        skills = [skill1, skill2]

        let session = LearningSession(
            id: UUID(),
            skillId: skill1.id,
            skillName: skill1.name,
            date: Date().addingTimeInterval(-7200),
            duration: 90,
            notes: "Studied animations"
        )

        learningSessions = [session]
        saveToUserDefaults()
    }
}
