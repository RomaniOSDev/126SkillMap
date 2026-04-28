//
//  SettingsViewModel.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Combine
import StoreKit
import UIKit

final class SettingsViewModel: ObservableObject {

    func open(_ link: ExternalLink) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
