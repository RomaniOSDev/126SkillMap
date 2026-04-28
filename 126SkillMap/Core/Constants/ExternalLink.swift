//
//  ExternalLink.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

enum ExternalLink {
    case privacyPolicy
    case termsOfUse

    /// Replace with your live URLs before release.
    var urlString: String {
        switch self {
        case .privacyPolicy:
            return "https://www.termsfeed.com/live/1089d9db-202f-43ed-9b7c-18d35b56e837"
        case .termsOfUse:
            return "https://www.termsfeed.com/live/304d1182-12e5-4e10-8c23-f72f379c1a50"
        }
    }

    var url: URL? {
        URL(string: urlString)
    }
}
