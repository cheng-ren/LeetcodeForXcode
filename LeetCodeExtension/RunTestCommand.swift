//
//  RunTestCommand.swift
//  LeetCodeExtension
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation
import XcodeKit
import AppKit

/// 运行测试用例命令
class RunTestCommand: NSObject, XCSourceEditorCommand {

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

        // 提取代码和测试用例
        let code = extractSolutionCode(from: buffer)
        let testCase = extractTestCase(from: buffer)

        // 从文件名提取题目 slug
        guard let titleSlug = extractTitleSlug(from: buffer) else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法识别题目"]))
            return
        }

        // 运行测试
        Task {
            do {
                let result = try await LeetCodeAPI.shared.runCode(
                    titleSlug: titleSlug,
                    code: code,
                    testCase: testCase
                )

                let message: String
                if result.isPassed {
                    message = "✅ 测试通过!\n运行时间: \(result.statusRuntime ?? "N/A")\n内存消耗: \(result.statusMemory ?? "N/A")"
                } else {
                    message = """
                    ❌ 测试失败
                    预期输出: \(result.expectedAnswer?.joined(separator: ", ") ?? "N/A")
                    实际输出: \(result.codeAnswer?.joined(separator: ", ") ?? "N/A")
                    """
                }

                await MainActor.run {
                    self.showAlert(title: "测试结果", message: message)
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

    private func extractTestCase(from buffer: XCSourceTextBuffer) -> String {
        // 从第一个测试用例中提取测试数据
        let lines = buffer.lines as! [String]
        for (index, line) in lines.enumerated() {
            if line.contains("@Test func testUnit") {
                // 查找接下来几行中的测试数据
                for i in index..<min(index + 10, lines.count) {
                    let testLine = lines[i]
                    if testLine.contains("SolutionTrain()") {
                        // 提取参数
                        // 这里需要根据实际情况解析
                        return "[]" // 简化实现
                    }
                }
            }
        }
        return "[]"
    }

    private func extractTitleSlug(from buffer: XCSourceTextBuffer) -> String? {
        // 从文件路径或注释中提取题目 slug
        let lines = buffer.lines as! [String]
        for line in lines {
            if line.contains("//") && line.contains(".swift") {
                let components = line.components(separatedBy: "/")
                if let fileName = components.last?.replacingOccurrences(of: ".swift", with: "") {
                    return titleToSlug(fileName)
                }
            }
        }
        return nil
    }

    private func titleToSlug(_ title: String) -> String {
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

