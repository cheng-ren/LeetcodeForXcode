//
//  User.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 用户信息
struct User: Codable {
    let username: String
    let realName: String?
    let avatar: String?
    let userSlug: String

    var displayName: String {
        realName ?? username
    }
}

/// 用户统计信息
struct UserStats: Codable {
    let acSubmissionNum: [SubmissionCount]
    let totalSubmissionNum: [SubmissionCount]

    struct SubmissionCount: Codable {
        let difficulty: String
        let count: Int
        let submissions: Int
    }

    var easySolved: Int {
        acSubmissionNum.first { $0.difficulty == "Easy" }?.count ?? 0
    }

    var mediumSolved: Int {
        acSubmissionNum.first { $0.difficulty == "Medium" }?.count ?? 0
    }

    var hardSolved: Int {
        acSubmissionNum.first { $0.difficulty == "Hard" }?.count ?? 0
    }

    var totalSolved: Int {
        acSubmissionNum.reduce(0) { $0 + $1.count }
    }
}

/// 登录凭证
struct LoginCredentials: Codable {
    let csrfToken: String
    let sessionId: String
    let username: String

    var isValid: Bool {
        !csrfToken.isEmpty && !sessionId.isEmpty
    }
}

