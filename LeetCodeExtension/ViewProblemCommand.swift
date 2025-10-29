//
//  ViewProblemCommand.swift
//  LeetCodeExtension
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation
import AppKit
import XcodeKit

/// 查看题目描述命令
class ViewProblemCommand: NSObject, XCSourceEditorCommand {

    func perform(with invocation: XCSourceEditorCommandInvocation, completionHandler: @escaping (Error?) -> Void) {
        // 获取当前文件路径
        guard let fileURL = invocation.buffer.contentUTI as? String,
              let filePath = invocation.buffer.completeBuffer as? String else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取文件路径"]))
            return
        }

        // 查找对应的 Markdown 文件
        let currentFile = (invocation.buffer as? XCSourceTextBuffer)?.selections.firstObject as? XCSourceTextRange

        if let path = findMarkdownFile(for: filePath) {
            // 打开 Markdown 文件
            openMarkdownFile(path: path)
            completionHandler(nil)
        } else {
            completionHandler(NSError(domain: "LeetCode", code: -1, userInfo: [NSLocalizedDescriptionKey: "未找到题目描述文件"]))
        }
    }

    private func findMarkdownFile(for swiftFilePath: String) -> String? {
        // 使用共享的文件管理器查找 Markdown 文件
        return LeetCodeFileManager.shared.findMarkdownFile(for: swiftFilePath)
    }

    private func openMarkdownFile(path: String) {
        // 使用 NSWorkspace 打开文件
        NSWorkspace.shared.open(URL(fileURLWithPath: path))
    }
}

