//
//  Contest.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 竞赛信息
struct Contest: Codable, Identifiable {
    let id: String
    let title: String
    let titleSlug: String
    let startTime: Date
    let duration: Int
    let description: String?
    let isVirtual: Bool

    var endTime: Date {
        startTime.addingTimeInterval(TimeInterval(duration))
    }

    var isOngoing: Bool {
        let now = Date()
        return now >= startTime && now <= endTime
    }

    var isUpcoming: Bool {
        Date() < startTime
    }

    var statusText: String {
        if isUpcoming { return "即将开始" }
        if isOngoing { return "进行中" }
        return "已结束"
    }
}

/// 每日一题
struct DailyChallenge: Codable {
    let date: String
    let problem: Problem
}

