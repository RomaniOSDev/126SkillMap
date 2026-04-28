//
//  LearningResourceType.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

enum LearningResourceType: String, CaseIterable, Codable {
    case course = "Course"
    case book = "Book"
    case video = "Video"
    case article = "Article"
    case practice = "Practice"
    case mentor = "Mentoring"
    case other = "Other"

    var icon: String {
        switch self {
        case .course: return "graduationcap"
        case .book: return "book"
        case .video: return "play.rectangle"
        case .article: return "doc.text"
        case .practice: return "hammer"
        case .mentor: return "person.2"
        case .other: return "folder"
        }
    }
}
