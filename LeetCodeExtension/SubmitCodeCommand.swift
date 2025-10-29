//
//  SubmitCodeCommand.swift
//  LeetCodeExtension
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation
import XcodeKit
import AppKit

/// 提交代码命令
class SubmitCodeCommand: NSObject, XCSourceEditorCommand {

    func perform(with invocation: XCSourceEditorCommandInvocation, completionHandler: @escaping (Error?) -> Void) {
        // 检查登录状态
        guard CredentialsManager.shared.isLoggedIn else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "请先在菜单栏应用中登录"]))
            return
        }

        // 获取当前文件的代码
        guard let buffer = invocation.buffer as? XCSourceTextBuffer else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取代码内容"]))
            return
        }

        // 提取代码
        let code = extractSolutionCode(from: buffer)

        // 从文件名提取题目 slug
        guard let titleSlug = extractTitleSlug(from: buffer) else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法识别题目"]))
            return
        }

        // 提交代码
        Task {
            do {
                let result = try await LeetCodeAPI.shared.submitCode(titleSlug: titleSlug, code: code)

                let message: String
                if result.isAccepted {
                    message = "✅ 通过!\n运行时间: \(result.runtime ?? "N/A")\n内存消耗: \(result.memory ?? "N/A")"
                } else {
                    message = "❌ \(result.status)\n通过测试: \(result.totalCorrect ?? 0)/\(result.totalTestcases ?? 0)"
                }

                await MainActor.run {
                    self.showAlert(title: "提交结果", message: message)
                }

                completionHandler(nil)
            } catch {
                completionHandler(error)
            }
        }
    }

    private func extractSolutionCode(from buffer: XCSourceTextBuffer) -> String {
        // 提取 SolutionTrain 类中的代码
        var inSolutionClass = false
        var braceCount = 0
        var solutionLines: [String] = []

        for line in buffer.lines as! [String] {
            if line.contains("class SolutionTrain") {
                inSolutionClass = true
            }

            if inSolutionClass {
                solutionLines.append(line)
                braceCount += line.components(separatedBy: "{").count - 1
                braceCount -= line.components(separatedBy: "}").count - 1

                if braceCount == 0 && solutionLines.count > 1 {
                    break
                }
            }
        }

        return solutionLines.joined()
    }

    private func extractTitleSlug(from buffer: XCSourceTextBuffer) -> String? {
        // 从文件路径或注释中提取题目 slug
        // 简化实现：从文件名提取
        let lines = buffer.lines as! [String]
        for line in lines {
            if line.contains("//") && line.contains(".swift") {
                // 提取文件名，转换为 slug
                let components = line.components(separatedBy: "/")
                if let fileName = components.last?.replacingOccurrences(of: ".swift", with: "") {
                    return titleToSlug(fileName)
                }
            }
        }
        return nil
    }

    private func titleToSlug(_ title: String) -> String {
        // 将中文标题转换为 slug（需要从题目列表中匹配）
        // 这里简化处理，实际应该从缓存中查找
        return title.lowercased().replacingOccurrences(of: " ", with: "-")
    }

    private func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "确定")
        alert.runModal()
    }
}

