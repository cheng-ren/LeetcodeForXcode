//
//  CredentialsManager.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 凭证管理器 - 管理登录状态
class CredentialsManager {
    static let shared = CredentialsManager()

    private let credentialsKey = "leetcode.credentials"
    private let userDefaults: UserDefaults

    private init() {
        // 使用 App Group 共享数据
        if let groupDefaults = UserDefaults(suiteName: "group.cc.rencheng.leetcode.macos") {
            self.userDefaults = groupDefaults
        } else {
            self.userDefaults = .standard
        }
    }

    var credentials: LoginCredentials? {
        get {
            guard let data = userDefaults.data(forKey: credentialsKey) else {
                return nil
            }
            return try? JSONDecoder().decode(LoginCredentials.self, from: data)
        }
        set {
            if let credentials = newValue {
                let data = try? JSONEncoder().encode(credentials)
                userDefaults.set(data, forKey: credentialsKey)
            } else {
                userDefaults.removeObject(forKey: credentialsKey)
            }
            userDefaults.synchronize()
        }
    }

    var isLoggedIn: Bool {
        credentials?.isValid ?? false
    }

    func logout() {
        credentials = nil
    }
}

