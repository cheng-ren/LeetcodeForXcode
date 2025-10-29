//
//  AppDelegate.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Cocoa
import SwiftUI
import UserNotifications

class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {

    var statusItem: NSStatusItem?
    var popover: NSPopover?
    
    override init() {
        super.init()
        print("🚀 AppDelegate init() 被调用")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🎯 applicationDidFinishLaunching 被调用")
        // 请求通知权限
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted {
                print("通知权限已授予")
            } else if let error = error {
                print("通知权限请求失败: \(error)")
            }
        }
        
        // 创建状态栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "chevron.left.forwardslash.chevron.right", accessibilityDescription: "LeetCode")
            button.action = #selector(togglePopover)
            button.target = self
        }

        // 创建 Popover
        let newPopover = NSPopover()
        newPopover.contentSize = NSSize(width: 400, height: 600)
        newPopover.behavior = .transient
        newPopover.animates = true
        newPopover.contentViewController = NSHostingController(rootView: ContentView())
        newPopover.delegate = self
        popover = newPopover
    }

    @objc func togglePopover(_ sender: Any?) {
        guard let button = statusItem?.button else { return }
        
        if let popover = popover, popover.isShown {
            popover.performClose(sender)
        } else {
            showPopover(relativeTo: button)
        }
    }
    
    private func showPopover(relativeTo button: NSStatusBarButton) {
        guard let popover = popover else { return }
        
        // 确保 popover 从状态栏按钮下方弹出
        let buttonFrame = button.bounds
        popover.show(relativeTo: buttonFrame, of: button, preferredEdge: .minY)
        
        // 激活应用，确保 popover 获得焦点
        NSApp.activate(ignoringOtherApps: true)
    }
    
    // MARK: - NSPopoverDelegate
    
    func popoverWillShow(_ notification: Notification) {
        print("📌 Popover 将要显示")
    }
    
    func popoverDidClose(_ notification: Notification) {
        print("📌 Popover 已关闭")
    }
}

