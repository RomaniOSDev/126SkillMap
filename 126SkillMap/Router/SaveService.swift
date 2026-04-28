//
//  SaveService.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

struct RouterSaveBridge {

    private static let xorKey: UInt8 = 73
    private static let lastURLKeyBytes: [UInt8] = [5, 40, 58, 61, 28, 59, 37]

    static var lastURL: URL? {
        get { UserDefaults.standard.url(forKey: decodedLastURLKey) }
        set { UserDefaults.standard.set(newValue, forKey: decodedLastURLKey) }
    }

    private static var decodedLastURLKey: String {
        String(bytes: lastURLKeyBytes.map { $0 ^ xorKey }, encoding: .utf8) ?? "LastUrl"
    }
}
