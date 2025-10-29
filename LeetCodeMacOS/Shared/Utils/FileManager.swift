//
//  FileManager.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 文件管理工具
class LeetCodeFileManager {
    static let shared = LeetCodeFileManager()

    private init() {}

    /// 创建题目文件
    func createProblemFiles(problem: ProblemDetail, savePath: URL) throws {
        let folderName = "\(problem.questionId).\(problem.titleCn)"
        let folderPath = savePath.appendingPathComponent(folderName)

        // 创建文件夹
        try FileManager.default.createDirectory(at: folderPath, withIntermediateDirectories: true)

        // 创建 Swift 文件
        let swiftFileName = "\(problem.titleCn).swift"
        let swiftFilePath = folderPath.appendingPathComponent(swiftFileName)
        let swiftContent = generateSwiftContent(problem: problem)
        try swiftContent.write(to: swiftFilePath, atomically: true, encoding: .utf8)

        // 创建 Markdown 文件
        let mdFileName = "\(problem.titleCn).md"
        let mdFilePath = folderPath.appendingPathComponent(mdFileName)
        let mdContent = generateMarkdownContent(problem: problem)
        try mdContent.write(to: mdFilePath, atomically: true, encoding: .utf8)
    }

    /// 生成 Swift 文件内容
    private func generateSwiftContent(problem: ProblemDetail) -> String {
        let swiftSnippet = problem.codeSnippets.first { $0.langSlug == "swift" }
        let code = swiftSnippet?.code ?? "// Swift 代码模板不可用"

        let date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        let dateString = formatter.string(from: date)

        let tags = problem.topicTags.map { ".\($0.nameTranslated)" }.joined(separator: ", ")

        return """
        //
        //  \(problem.titleCn).swift
        //  LeetCode
        //
        //  Created by LeetCode Extension on \(dateString).
        //

        import Testing

        @Suite(.tags(\(tags.isEmpty ? "" : tags)))
        struct \(sanitizeStructName(problem.titleCn)) {

            /// 解法
            class Solution {
                \(indentCode(code, spaces: 4))
            }

            /// 自测
            class SolutionTrain {
                \(indentCode(code, spaces: 4))
            }

            @Test func testUnit0() async throws {
                // TODO: 添加测试用例
                let solution = SolutionTrain()
                // #expect(solution.method() == expectedValue)
            }

            @Test func showProblem() async throws {
                showMarkdown(#filePath)
            }

        }


        """
    }

    /// 生成 Markdown 文件内容
    private func generateMarkdownContent(problem: ProblemDetail) -> String {
        let url = "https://leetcode.cn/problems/\(problem.titleCn.lowercased())/"
        let content = htmlToMarkdown(problem.translatedContent)

        return """
        # [\(problem.questionId).\(problem.titleCn)](\(url))

        \(content)
        """
    }

    /// HTML 转 Markdown（简化版）
    private func htmlToMarkdown(_ html: String) -> String {
        var markdown = html

        // 移除所有 HTML 标签
        markdown = markdown.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)

        // 解码 HTML 实体
        markdown = markdown.replacingOccurrences(of: "&nbsp;", with: " ")
        markdown = markdown.replacingOccurrences(of: "&lt;", with: "<")
        markdown = markdown.replacingOccurrences(of: "&gt;", with: ">")
        markdown = markdown.replacingOccurrences(of: "&amp;", with: "&")
        markdown = markdown.replacingOccurrences(of: "&quot;", with: "\"")

        return markdown.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 代码缩进
    private func indentCode(_ code: String, spaces: Int) -> String {
        let indent = String(repeating: " ", count: spaces)
        return code.components(separatedBy: .newlines)
            .map { indent + $0 }
            .joined(separator: "\n")
    }

    /// 清理结构体名称
    private func sanitizeStructName(_ name: String) -> String {
        var sanitized = name.replacingOccurrences(of: " ", with: "")
        sanitized = sanitized.replacingOccurrences(of: "-", with: "")
        sanitized = sanitized.replacingOccurrences(of: ".", with: "")
        sanitized = sanitized.replacingOccurrences(of: "/", with: "")
        return sanitized.isEmpty ? "Problem" : sanitized
    }

    /// 查找题目 Markdown 文件
    func findMarkdownFile(for swiftFilePath: String) -> String? {
        let url = URL(fileURLWithPath: swiftFilePath)
        let directory = url.deletingLastPathComponent()
        let fileName = url.deletingPathExtension().lastPathComponent
        let mdPath = directory.appendingPathComponent("\(fileName).md")

        if FileManager.default.fileExists(atPath: mdPath.path) {
            return mdPath.path
        }
        return nil
    }
}

