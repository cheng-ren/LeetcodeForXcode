//
//  Problem.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// LeetCode 题目模型
struct Problem: Codable, Identifiable, Hashable {
    let id: String
    let questionId: String
    let title: String
    let titleCn: String
    let titleSlug: String
    let difficulty: Difficulty
    let isPaidOnly: Bool
    let topicTags: [Tag]
    let status: Status?
    let acRate: Double
    let content: String?
    let translatedContent: String?

    var displayTitle: String {
        "\(questionId). \(titleCn)"
    }

    enum Difficulty: String, Codable {
        case easy = "EASY"
        case medium = "MEDIUM"
        case hard = "HARD"

        var displayName: String {
            switch self {
            case .easy: return "简单"
            case .medium: return "中等"
            case .hard: return "困难"
            }
        }

        var color: String {
            switch self {
            case .easy: return "green"
            case .medium: return "orange"
            case .hard: return "red"
            }
        }
    }

    enum Status: String, Codable {
        case notStarted = "NOT_STARTED"
        case accepted = "AC"
        case tried = "TRIED"
    }
}

/// 题目标签
struct Tag: Codable, Hashable {
    let name: String
    let nameTranslated: String
    let slug: String
}

/// 题目列表响应
struct ProblemsResponse: Codable {
    let total: Int
    let problems: [Problem]
}

/// 题目详情
struct ProblemDetail: Codable {
    let questionId: String
    let title: String
    let titleCn: String
    let content: String
    let translatedContent: String
    let difficulty: Problem.Difficulty
    let topicTags: [Tag]
    let codeSnippets: [CodeSnippet]
    let sampleTestCase: String
    let exampleTestcases: String?
}

/// 代码片段
struct CodeSnippet: Codable {
    let lang: String
    let langSlug: String
    let code: String
}

