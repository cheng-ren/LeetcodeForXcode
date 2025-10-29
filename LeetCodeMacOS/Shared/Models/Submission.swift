//
//  Submission.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 提交记录
struct Submission: Codable, Identifiable {
    let id: String
    let timestamp: Date
    let statusDisplay: String
    let runtime: String?
    let memory: String?
    let lang: String
    let code: String?

    var isAccepted: Bool {
        statusDisplay == "Accepted" || statusDisplay == "通过"
    }

    var statusEmoji: String {
        if isAccepted { return "✅" }
        if statusDisplay.contains("Wrong Answer") { return "❌" }
        if statusDisplay.contains("Time Limit") { return "⏱" }
        if statusDisplay.contains("Memory Limit") { return "💾" }
        if statusDisplay.contains("Runtime Error") { return "💥" }
        if statusDisplay.contains("Compile Error") { return "🔧" }
        return "⚠️"
    }
}

/// 提交结果
struct SubmitResult: Codable {
    let submissionId: String
    let status: String
    let runtime: String?
    let memory: String?
    let totalCorrect: Int?
    let totalTestcases: Int?
    let expectedOutput: String?
    let codeOutput: String?
    let lastTestcase: String?
    let runtimePercentile: Double?
    let memoryPercentile: Double?

    var isAccepted: Bool {
        status == "Accepted"
    }
}

/// 运行测试结果
struct RunResult: Codable {
    let status: String
    let codeAnswer: [String]?
    let expectedAnswer: [String]?
    let statusRuntime: String?
    let statusMemory: String?
    let correctAnswer: Bool?
    let totalCorrect: Int?
    let totalTestcases: Int?

    var isPassed: Bool {
        correctAnswer == true || totalCorrect == totalTestcases
    }
}

