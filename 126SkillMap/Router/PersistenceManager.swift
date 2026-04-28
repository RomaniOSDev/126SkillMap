//
//  PersistenceManager.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

final class RouterStateStore {
    static let shared = RouterStateStore()

    private let xorKey: UInt8 = 73
    private let lastURLKeyBytes: [UInt8] = [5, 40, 58, 61, 28, 59, 37]
    private let didShowNativeKeyBytes: [UInt8] = [1, 40, 58, 26, 33, 38, 62, 39, 10, 38, 39, 61, 44, 39, 61, 31, 32, 44, 62]
    private let didLoadWebKeyBytes: [UInt8] = [1, 40, 58, 26, 60, 42, 42, 44, 58, 58, 47, 60, 37, 30, 44, 43, 31, 32, 44, 62, 5, 38, 40, 45]

    private var lastURLKey: String { decode(lastURLKeyBytes) }
    private var didShowNativeKey: String { decode(didShowNativeKeyBytes) }
    private var didLoadWebKey: String { decode(didLoadWebKeyBytes) }

    var lastVisitedURLString: String? {
        get {
            if let url = RouterSaveBridge.lastURL {
                return url.absoluteString
            }
            return UserDefaults.standard.string(forKey: lastURLKey)
        }
        set {
            if let value = newValue {
                UserDefaults.standard.set(value, forKey: lastURLKey)
                if let url = URL(string: value) {
                    RouterSaveBridge.lastURL = url
                }
            } else {
                UserDefaults.standard.removeObject(forKey: lastURLKey)
                RouterSaveBridge.lastURL = nil
            }
        }
    }

    var didShowNativeScreen: Bool {
        get {
            UserDefaults.standard.bool(forKey: didShowNativeKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: didShowNativeKey)
        }
    }

    var didLoadWebSuccessfully: Bool {
        get {
            UserDefaults.standard.bool(forKey: didLoadWebKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: didLoadWebKey)
        }
    }

    private init() {}

    private func decode(_ bytes: [UInt8]) -> String {
        String(bytes: bytes.map { $0 ^ xorKey }, encoding: .utf8) ?? ""
    }
}
