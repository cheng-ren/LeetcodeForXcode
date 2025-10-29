//
//  ConfigManager.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 配置管理器
class ConfigManager {
    static let shared = ConfigManager()

    private let userDefaults: UserDefaults
    private let savePathKey = "leetcode.savePath"

    private init() {
        if let groupDefaults = UserDefaults(suiteName: "group.cc.rencheng.leetcode.macos") {
            self.userDefaults = groupDefaults
        } else {
            self.userDefaults = .standard
        }
    }

    /// 题目保存路径
    var savePath: URL {
        get {
            if let pathString = userDefaults.string(forKey: savePathKey),
               let url = URL(string: pathString) {
                return url
            }
            // 默认路径
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            return documentsPath.appendingPathComponent("LeetCode/所有题目")
        }
        set {
            userDefaults.set(newValue.absoluteString, forKey: savePathKey)
            userDefaults.synchronize()
        }
    }

    /// 获取 App Group 容器路径
    var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.cc.rencheng.leetcode.macos")
    }

    /// 缓存路径
    var cacheURL: URL? {
        containerURL?.appendingPathComponent("Cache")
    }
}

