//
//  ContentViewModel.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation
import Combine
import UserNotifications

@MainActor
class ContentViewModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var username = ""
    @Published var errorMessage: String?
    @Published var selectedTab = 0

    @Published var problems: [Problem] = []
    @Published var isLoadingProblems = false

    @Published var dailyChallenge: DailyChallenge?
    @Published var isLoadingDaily = false

    @Published var contests: [Contest] = []

    @Published var savePath: URL {
        didSet {
            ConfigManager.shared.savePath = savePath
        }
    }

    private let api = LeetCodeAPI.shared
    private let fileManager = LeetCodeFileManager.shared

    init() {
        self.savePath = ConfigManager.shared.savePath
        checkLoginStatus()
    }

    func checkLoginStatus() {
        isLoggedIn = CredentialsManager.shared.isLoggedIn
        if isLoggedIn {
            Task {
                await loadUserInfo()
            }
        }
    }

    func login(username: String, password: String) async {
        errorMessage = nil
        do {
            _ = try await api.login(username: username, password: password)
            isLoggedIn = true
            self.username = username
            await loadUserInfo()
        } catch {
            errorMessage = "登录失败: \(error.localizedDescription)"
        }
    }

    func logout() {
        CredentialsManager.shared.logout()
        isLoggedIn = false
        username = ""
        problems = []
        dailyChallenge = nil
        contests = []
    }

    func loadUserInfo() async {
        do {
            let user = try await api.getUserInfo()
            username = user.displayName
        } catch {
            print("加载用户信息失败: \(error)")
        }
    }

    func loadProblems() async {
        isLoadingProblems = true
        defer { isLoadingProblems = false }

        do {
            problems = try await api.getProblems(limit: 100)
        } catch {
            errorMessage = "加载题目失败: \(error.localizedDescription)"
        }
    }

    func loadDailyChallenge() async {
        isLoadingDaily = true
        defer { isLoadingDaily = false }

        do {
            dailyChallenge = try await api.getDailyChallenge()
        } catch {
            print("加载每日一题失败: \(error)")
        }
    }

    func downloadProblem(_ problem: Problem) async {
        do {
            // 获取题目详情
            let detail = try await api.getProblemDetail(titleSlug: problem.titleSlug)

            // 创建文件
            try fileManager.createProblemFiles(problem: detail, savePath: savePath)

            // 显示成功通知
            showNotification(title: "下载成功", message: "题目 \(problem.displayTitle) 已保存")
        } catch {
            showNotification(title: "下载失败", message: error.localizedDescription)
        }
    }

    private func showNotification(title: String, message: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("通知发送失败: \(error)")
            }
        }
    }
}

