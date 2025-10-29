//
//  SourceEditorExtension.swift
//  LeetCodeExtension
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation
import XcodeKit

class SourceEditorExtension: NSObject, XCSourceEditorExtension {

    func extensionDidFinishLaunching() {
        // 扩展启动时的初始化工作
        print("LeetCode Extension loaded")
    }
}

