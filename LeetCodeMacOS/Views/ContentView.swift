//
//  ContentView.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部工具栏
                HeaderView(viewModel: viewModel)

                Divider()

                // 主要内容区域
                if viewModel.isLoggedIn {
                    mainContent
                } else {
                    LoginView(viewModel: viewModel)
                }
            }
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        TabView(selection: $viewModel.selectedTab) {
            ProblemListView(viewModel: viewModel)
                .tabItem {
                    Label("题库", systemImage: "list.bullet")
                }
                .tag(0)

            DailyChallengeView(viewModel: viewModel)
                .tabItem {
                    Label("每日一题", systemImage: "calendar")
                }
                .tag(1)

            ContestView(viewModel: viewModel)
                .tabItem {
                    Label("竞赛", systemImage: "trophy")
                }
                .tag(2)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("设置", systemImage: "gear")
                }
                .tag(3)
        }
        .frame(height: 550)
    }
}

// MARK: - Header View
struct HeaderView: View {
    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        HStack {
            Text("LeetCode Swift")
                .font(.headline)

            Spacer()

            if viewModel.isLoggedIn {
                Text(viewModel.username)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

// MARK: - Login View
struct LoginView: View {
    @ObservedObject var viewModel: ContentViewModel
    @State private var username = ""
    @State private var password = ""
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)

            Text("登录 LeetCode.cn")
                .font(.title2)
                .fontWeight(.semibold)

            VStack(spacing: 12) {
                TextField("用户名/邮箱", text: $username)
                    .textFieldStyle(.roundedBorder)

                SecureField("密码", text: $password)
                    .textFieldStyle(.roundedBorder)

                Button(action: login) {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("登录")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(username.isEmpty || password.isEmpty || isLoading)
            }
            .padding(.horizontal, 40)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func login() {
        isLoading = true
        Task {
            await viewModel.login(username: username, password: password)
            isLoading = false
        }
    }
}

// MARK: - Problem List View
struct ProblemListView: View {
    @ObservedObject var viewModel: ContentViewModel
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 0) {
            // 搜索栏
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("搜索题目", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            .padding()

            // 题目列表
            if viewModel.isLoadingProblems {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filteredProblems) { problem in
                    ProblemRow(problem: problem, onDownload: {
                        Task {
                            await viewModel.downloadProblem(problem)
                        }
                    })
                }
            }
        }
        .onAppear {
            if viewModel.problems.isEmpty {
                Task {
                    await viewModel.loadProblems()
                }
            }
        }
    }

    private var filteredProblems: [Problem] {
        if searchText.isEmpty {
            return viewModel.problems
        }
        return viewModel.problems.filter {
            $0.titleCn.localizedCaseInsensitiveContains(searchText) ||
            $0.questionId.contains(searchText)
        }
    }
}

struct ProblemRow: View {
    let problem: Problem
    let onDownload: () -> Void

    var body: some View {
        HStack {
            // 题号
            Text(problem.questionId)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 40, alignment: .leading)

            // 标题
            Text(problem.titleCn)
                .lineLimit(1)

            Spacer()

            // 难度
            Text(problem.difficulty.displayName)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(difficultyColor(problem.difficulty).opacity(0.2))
                .foregroundColor(difficultyColor(problem.difficulty))
                .cornerRadius(4)

            // 下载按钮
            Button(action: onDownload) {
                Image(systemName: "arrow.down.circle")
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func difficultyColor(_ difficulty: Problem.Difficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

// MARK: - Daily Challenge View
struct DailyChallengeView: View {
    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        VStack {
            if let daily = viewModel.dailyChallenge {
                VStack(spacing: 20) {
                    Text("📅 每日一题")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(daily.date)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ProblemRow(problem: daily.problem, onDownload: {
                        Task {
                            await viewModel.downloadProblem(daily.problem)
                        }
                    })
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

                    Spacer()
                }
                .padding()
            } else if viewModel.isLoadingDaily {
                ProgressView()
            } else {
                Text("加载每日一题失败")
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            Task {
                await viewModel.loadDailyChallenge()
            }
        }
    }
}

// MARK: - Contest View
struct ContestView: View {
    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        VStack {
            Text("🏆 竞赛")
                .font(.title2)
                .fontWeight(.bold)
                .padding()

            if viewModel.contests.isEmpty {
                Text("暂无竞赛信息")
                    .foregroundColor(.secondary)
            } else {
                List(viewModel.contests) { contest in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(contest.title)
                            .font(.headline)
                        Text(contest.statusText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        Form {
            Section("保存路径") {
                HStack {
                    Text(viewModel.savePath.path)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    Spacer()

                    Button("选择") {
                        selectSavePath()
                    }
                }
            }

            Section("账户") {
                Button("退出登录") {
                    viewModel.logout()
                }
                .foregroundColor(.red)
            }

            Section("关于") {
                HStack {
                    Text("版本")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }

    private func selectSavePath() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            viewModel.savePath = url
        }
    }
}

