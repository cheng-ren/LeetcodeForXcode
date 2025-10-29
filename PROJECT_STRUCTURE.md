# 项目结构说明

## 目录结构

```
Leetcode_extension/
│
├── LeetCodeSwift/                    # macOS 菜单栏应用
│   ├── App/
│   │   └── AppDelegate.swift        # 应用入口，创建菜单栏图标
│   ├── Views/
│   │   └── ContentView.swift        # 主界面，包含所有 SwiftUI 视图
│   ├── ViewModels/
│   │   └── ContentViewModel.swift   # 视图模型，处理业务逻辑
│   ├── Resources/                   # 资源文件（图标、图片等）
│   └── Info.plist                   # 应用配置文件
│
├── LeetCodeExtension/                # Xcode 源代码编辑器扩展
│   ├── SourceEditorExtension.swift  # 扩展入口
│   ├── ViewProblemCommand.swift     # 查看题目描述命令
│   ├── RunTestCommand.swift         # 运行测试用例命令
│   ├── SubmitCodeCommand.swift      # 提交代码命令
│   └── Info.plist                   # 扩展配置文件
│
├── Shared/                           # 共享代码（App 和 Extension 都使用）
│   ├── Models/                      # 数据模型
│   │   ├── Problem.swift           # 题目模型
│   │   ├── User.swift              # 用户模型
│   │   ├── Contest.swift           # 竞赛模型
│   │   └── Submission.swift        # 提交记录模型
│   │
│   ├── Network/                     # 网络层
│   │   └── NetworkManager.swift    # 网络请求管理器
│   │
│   ├── API/                         # LeetCode API 封装
│   │   └── LeetCodeAPI.swift       # LeetCode API 接口
│   │
│   └── Utils/                       # 工具类
│       ├── CredentialsManager.swift # 登录凭证管理
│       ├── ConfigManager.swift      # 配置管理
│       └── FileManager.swift        # 文件管理（题目下载）
│
├── LeetCodeSwift.entitlements        # 主应用权限配置
├── LeetCodeExtension.entitlements    # 扩展权限配置
│
├── README.md                         # 项目说明
├── SETUP_GUIDE.md                    # 详细配置指南
├── PROJECT_STRUCTURE.md              # 本文件
├── LICENSE                           # 开源许可证
├── .gitignore                        # Git 忽略文件
└── setup_project.sh                  # 项目设置脚本
```

## 核心组件说明

### 1. macOS 菜单栏应用 (LeetCodeSwift)

#### AppDelegate.swift
- **功能**: 应用程序入口
- **职责**:
  - 创建状态栏图标
  - 初始化 Popover 弹窗
  - 处理点击事件

#### ContentView.swift
- **功能**: 主界面 UI
- **包含的视图**:
  - `LoginView`: 登录界面
  - `ProblemListView`: 题目列表
  - `DailyChallengeView`: 每日一题
  - `ContestView`: 竞赛信息
  - `SettingsView`: 设置界面

#### ContentViewModel.swift
- **功能**: 业务逻辑处理
- **主要方法**:
  - `login()`: 处理登录
  - `loadProblems()`: 加载题目列表
  - `downloadProblem()`: 下载题目到本地
  - `loadDailyChallenge()`: 加载每日一题

### 2. Xcode Extension (LeetCodeExtension)

#### ViewProblemCommand.swift
- **功能**: 查看题目描述
- **实现**: 查找并打开对应的 Markdown 文件

#### RunTestCommand.swift
- **功能**: 运行测试用例
- **流程**:
  1. 提取代码
  2. 提取测试用例
  3. 调用 LeetCode API
  4. 显示结果

#### SubmitCodeCommand.swift
- **功能**: 提交代码
- **流程**:
  1. 提取代码
  2. 识别题目
  3. 调用 LeetCode API 提交
  4. 显示结果

### 3. 共享模块 (Shared)

#### 数据模型 (Models/)

**Problem.swift**
```swift
struct Problem {
    let id: String
    let questionId: String      // 题号（如 "1"）
    let title: String           // 英文标题
    let titleCn: String         // 中文标题
    let titleSlug: String       // URL slug
    let difficulty: Difficulty  // 难度
    let topicTags: [Tag]       // 标签
    let status: Status?         // 完成状态
    // ...
}
```

**User.swift**
```swift
struct User {
    let username: String
    let realName: String?
    let avatar: String?
    let userSlug: String
}

struct LoginCredentials {
    let csrfToken: String
    let sessionId: String
    let username: String
}
```

**Contest.swift**
```swift
struct Contest {
    let id: String
    let title: String
    let startTime: Date
    let duration: Int
    // ...
}

struct DailyChallenge {
    let date: String
    let problem: Problem
}
```

**Submission.swift**
```swift
struct Submission {
    let id: String
    let timestamp: Date
    let statusDisplay: String
    let runtime: String?
    let memory: String?
    // ...
}
```

#### 网络层 (Network/)

**NetworkManager.swift**
- HTTP 请求封装
- GraphQL 请求支持
- Cookie 管理
- 错误处理

#### API 层 (API/)

**LeetCodeAPI.swift**
主要方法：
- `login()`: 登录
- `getUserInfo()`: 获取用户信息
- `getProblems()`: 获取题目列表
- `getProblemDetail()`: 获取题目详情
- `getDailyChallenge()`: 获取每日一题
- `runCode()`: 运行代码测试
- `submitCode()`: 提交代码

#### 工具类 (Utils/)

**CredentialsManager.swift**
- 使用 UserDefaults (App Group) 存储登录凭证
- 在 App 和 Extension 间共享登录状态

**ConfigManager.swift**
- 管理用户设置
- 题目保存路径配置
- App Group 容器访问

**FileManager.swift**
- 创建题目文件夹
- 生成 Swift 代码文件
- 生成 Markdown 描述文件
- HTML 转 Markdown

## 数据流

### 登录流程
```
用户输入凭证
    ↓
ContentViewModel.login()
    ↓
LeetCodeAPI.login()
    ↓
NetworkManager.request()
    ↓
保存到 CredentialsManager
    ↓
更新 UI 状态
```

### 下载题目流程
```
用户选择题目
    ↓
ContentViewModel.downloadProblem()
    ↓
LeetCodeAPI.getProblemDetail()
    ↓
LeetCodeFileManager.createProblemFiles()
    ↓
创建文件夹和文件
    ↓
显示成功通知
```

### Extension 提交流程
```
用户在 Xcode 右键选择"提交代码"
    ↓
SubmitCodeCommand.perform()
    ↓
提取代码 + 识别题目
    ↓
LeetCodeAPI.submitCode()
    ↓
轮询结果
    ↓
显示弹窗
```

## App Group 数据共享

### 共享标识
```
group.com.leetcode.swift
```

### 共享数据
1. **UserDefaults**
   - 登录凭证
   - 用户设置
   - 题目保存路径

2. **文件容器**
   - 题目列表缓存
   - 竞赛数据缓存
   - 提交历史

### 访问方式
```swift
let userDefaults = UserDefaults(suiteName: "group.com.leetcode.swift")
let containerURL = FileManager.default.containerURL(
    forSecurityApplicationGroupIdentifier: "group.com.leetcode.swift"
)
```

## 文件生成格式

### Swift 文件模板
```swift
//
//  题目名称.swift
//  LeetCode
//
//  Created by LeetCode Extension on 日期.
//

import Testing

@Suite(.tags(.标签))
struct 题目名称 {

    /// 解法
    class Solution {
        // LeetCode 提供的代码模板
    }

    /// 自测
    class SolutionTrain {
        // 用户练习的代码
    }

    @Test func testUnit0() async throws {
        // 测试用例
    }

    @Test func showProblem() async throws {
        showMarkdown(#filePath)
    }
}
```

### Markdown 文件模板
```markdown
# [题号.题目名称](LeetCode链接)

题目描述内容...

**示例 1：**
...

**提示：**
...
```

## 技术栈

- **语言**: Swift 5.7+
- **UI 框架**: SwiftUI
- **网络**: URLSession + async/await
- **数据持久化**: UserDefaults (App Group)
- **扩展框架**: XcodeKit (XCSourceEditorExtension)

## 安全性

1. **App Sandbox**: 启用沙盒保护
2. **App Groups**: 安全的数据共享
3. **网络权限**: 仅允许必要的网络访问
4. **文件访问**: 用户选择的目录才能访问

## 性能优化

1. **异步请求**: 使用 async/await 避免阻塞
2. **缓存**: 题目列表本地缓存
3. **延迟加载**: 按需加载题目详情
4. **轮询优化**: 合理的轮询间隔

## 扩展性

项目设计支持以下扩展：

1. **添加新的 API**
   - 在 `LeetCodeAPI.swift` 中添加新方法

2. **添加新的视图**
   - 在 `Views/` 中创建新的 SwiftUI 视图

3. **添加新的 Extension 命令**
   - 创建新的 Command 类
   - 在 Extension Info.plist 中注册

4. **支持更多语言**
   - 修改 `FileManager.swift` 生成模板
   - 扩展 API 支持多语言

## 调试技巧

### 调试主应用
```bash
# 在 Xcode 中选择 LeetCodeSwift scheme
# 按 ⌘R 运行
# 查看控制台输出
```

### 调试 Extension
```bash
# 在 Xcode 中选择 LeetCodeExtension scheme
# 按 ⌘R 运行（会打开新的 Xcode 实例）
# 在新 Xcode 中打开测试项目
# 触发 Extension 命令
# 在原 Xcode 中查看调试输出
```

### 查看 App Group 数据
```swift
if let container = FileManager.default.containerURL(
    forSecurityApplicationGroupIdentifier: "group.com.leetcode.swift"
) {
    print("App Group 路径:", container.path)
    // 使用 Finder 打开该路径查看文件
}
```

## 常见问题

参见 `SETUP_GUIDE.md` 中的"常见问题解决"章节。

---

更新日期: 2025-10-28

