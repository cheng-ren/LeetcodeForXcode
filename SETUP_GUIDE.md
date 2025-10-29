# LeetCode Swift Extension 详细配置指南

本指南将帮助你完成 LeetCode Swift Extension 项目的完整配置。

## 前置要求

- macOS 12.0 或更高版本
- Xcode 14.0 或更高版本
- Apple Developer 账号（用于代码签名）

## 详细步骤

### 第一步：创建 Xcode 项目

1. **打开 Xcode**
   ```
   打开 Xcode 应用程序
   ```

2. **创建新项目**
   - 点击 `File` → `New` → `Project...`
   - 或按快捷键 `⌘⇧N`

3. **选择项目模板**
   - 在左侧选择 `macOS`
   - 选择 `App` 模板
   - 点击 `Next`

4. **配置项目**
   - Product Name: `LeetCodeSwift`
   - Team: 选择你的开发团队
   - Organization Identifier: `com.leetcode`
   - Bundle Identifier: `com.leetcode.swift` (自动生成)
   - Interface: `SwiftUI`
   - Language: `Swift`
   - ❌ 取消勾选 `Use Core Data`
   - ❌ 取消勾选 `Include Tests`
   - 点击 `Next`

5. **选择保存位置**
   - 浏览到 `/Users/rencheng/Documents/GitHub/Leetcode_extension`
   - ⚠️ 注意：选择这个文件夹，Xcode 会在其中创建项目
   - 点击 `Create`

### 第二步：添加 Xcode Extension Target

1. **添加新 Target**
   - 在项目导航器中，选择项目文件（蓝色图标）
   - 点击左下角的 `+` 按钮（在 TARGETS 列表下方）
   - 或者 `File` → `New` → `Target...`

2. **选择 Extension 模板**
   - 在左侧选择 `macOS`
   - 滚动找到 `Xcode Source Editor Extension`
   - 点击 `Next`

3. **配置 Extension**
   - Product Name: `LeetCodeExtension`
   - Team: 选择相同的开发团队
   - Language: `Swift`
   - Bundle Identifier: `com.leetcode.swift.extension` (自动生成)
   - 点击 `Finish`

4. **激活 Extension Scheme**
   - 当提示 "Activate 'LeetCodeExtension' scheme?" 时
   - 点击 `Activate`

### 第三步：配置 App Groups

App Groups 用于在主应用和扩展之间共享数据。

#### 配置主应用 (LeetCodeSwift)

1. **选择 LeetCodeSwift Target**
   - 在项目设置中，选择 `LeetCodeSwift` target
   - 点击 `Signing & Capabilities` 标签

2. **添加 App Groups 能力**
   - 点击 `+ Capability` 按钮
   - 搜索并选择 `App Groups`

3. **配置 App Group**
   - 点击 `+` 按钮添加新的 App Group
   - 输入: `group.com.leetcode.swift`
   - 勾选该 App Group

4. **添加网络权限**
   - 再次点击 `+ Capability`
   - 添加 `Network` (如果需要)

#### 配置扩展 (LeetCodeExtension)

1. **选择 LeetCodeExtension Target**
   - 选择 `LeetCodeExtension` target
   - 点击 `Signing & Capabilities` 标签

2. **添加相同的 App Groups**
   - 点击 `+ Capability`
   - 添加 `App Groups`
   - 勾选 `group.com.leetcode.swift`（应该自动出现）

### 第四步：整理和导入源代码

1. **删除自动生成的文件**

   在项目导航器中，删除以下文件（移到废纸篓）：

   主应用部分：
   - `LeetCodeSwiftApp.swift`（保留或合并到我们的代码）
   - `ContentView.swift`
   - 任何其他自动生成的 SwiftUI 文件

   扩展部分：
   - `SourceEditorExtension.swift`（会被替换）
   - `SourceEditorCommand.swift`

2. **添加 Shared 文件夹**
   - 在 Finder 中，找到项目目录
   - 将 `Shared` 文件夹拖入 Xcode 项目导航器
   - 在弹出的对话框中：
     - ✅ 勾选 `Create groups`
     - ❌ 取消 `Copy items if needed`
     - ✅ 勾选 `LeetCodeSwift` target
     - ✅ 勾选 `LeetCodeExtension` target
     - 点击 `Finish`

3. **添加 LeetCodeSwift 文件夹**
   - 将 `LeetCodeSwift` 文件夹中的以下子文件夹拖入项目：
     - `App`
     - `Views`
     - `ViewModels`
     - `Resources`
   - 在弹出的对话框中：
     - ✅ 勾选 `Create groups`
     - ❌ 取消 `Copy items if needed`
     - ✅ 只勾选 `LeetCodeSwift` target
     - 点击 `Finish`

4. **添加 LeetCodeExtension 文件**
   - 将 `LeetCodeExtension` 文件夹中的所有 `.swift` 文件拖入项目：
     - `SourceEditorExtension.swift`
     - `ViewProblemCommand.swift`
     - `RunTestCommand.swift`
     - `SubmitCodeCommand.swift`
   - 在弹出的对话框中：
     - ✅ 勾选 `Create groups`
     - ❌ 取消 `Copy items if needed`
     - ✅ 只勾选 `LeetCodeExtension` target
     - 点击 `Finish`

### 第五步：配置 Info.plist 和 Entitlements

#### 主应用 Info.plist

1. 在项目导航器中找到 `LeetCodeSwift` 下的 `Info.plist`
2. 添加以下配置：

```xml
<key>LSUIElement</key>
<true/>
```

这会让应用作为菜单栏应用运行（不显示在 Dock）。

#### Extension Info.plist

Extension 的 Info.plist 已经包含了正确的配置，确保包含以下内容：

- XCSourceEditorCommandDefinitions（三个命令）
- XCSourceEditorExtensionPrincipalClass

#### Entitlements

1. **主应用 Entitlements**
   - 文件应该自动生成在 `LeetCodeSwift/LeetCodeSwift.entitlements`
   - 确保包含 App Groups 配置

2. **Extension Entitlements**
   - 文件应该自动生成在 `LeetCodeExtension/LeetCodeExtension.entitlements`
   - 确保包含 App Groups 配置

### 第六步：配置 Build Settings

1. **选择项目文件**
   - 在项目导航器中选择蓝色的项目图标

2. **配置 Project Build Settings**
   - 选择 `Build Settings` 标签
   - 搜索 `Deployment Target`
   - 设置 `macOS Deployment Target` 为 `12.0`

3. **为每个 Target 配置**
   - 对 `LeetCodeSwift` 和 `LeetCodeExtension` 都检查
   - 确保 `Swift Language Version` 为 `Swift 5`

### 第七步：编译和测试

1. **选择 LeetCodeSwift Scheme**
   - 在 Xcode 顶部工具栏，scheme 选择器中选择 `LeetCodeSwift`
   - 选择 `My Mac` 作为运行目标

2. **编译项目**
   - 按 `⌘B` 编译
   - 检查是否有编译错误
   - 如果有错误，根据提示修复

3. **运行应用**
   - 按 `⌘R` 运行
   - 应该会在菜单栏看到 LeetCode 图标
   - 点击图标测试应用功能

### 第八步：启用 Xcode Extension

1. **打开系统偏好设置**
   - 点击 Apple 菜单 → `System Settings`（或 `System Preferences`）

2. **找到扩展设置**
   - macOS Ventura+: `Privacy & Security` → `Extensions` → `Xcode Source Editor`
   - macOS Monterey: `Extensions` → `Xcode Source Editor`

3. **启用扩展**
   - 找到 `LeetCode Extension`
   - 勾选启用

4. **重启 Xcode**
   - 完全退出 Xcode
   - 重新打开 Xcode

5. **测试扩展**
   - 在 Xcode 中打开一个 Swift 文件
   - 右键点击编辑器
   - 应该能看到 `LeetCode Extension` 菜单项

## 常见问题解决

### 问题 1：编译错误 - Cannot find type 'XXX' in scope

**原因**：文件可能没有添加到正确的 target

**解决方法**：
1. 选择出错的文件
2. 在右侧 File Inspector 中检查 `Target Membership`
3. 确保勾选了正确的 target（Shared 文件应该同时勾选两个 target）

### 问题 2：扩展没有出现在系统偏好设置中

**原因**：签名配置问题或扩展未正确嵌入

**解决方法**：
1. 检查 Extension 的 Bundle Identifier 是否正确
2. 确保 Extension 的 `Embed` 设置正确：
   - 选择 LeetCodeSwift target
   - Build Phases → Embed App Extensions
   - 应该包含 LeetCodeExtension.appex

### 问题 3：App Groups 配置失败

**原因**：需要付费的 Apple Developer 账号

**解决方法**：
1. 确保使用的是付费 Apple Developer 账号
2. 如果使用免费账号，App Groups 可能无法使用
3. 考虑使用其他数据共享方式（如文件系统）

### 问题 4：运行时崩溃

**原因**：可能是 SwiftUI 或网络权限问题

**解决方法**：
1. 检查控制台日志
2. 确保 Entitlements 配置正确
3. 检查是否有代码逻辑错误

## 测试清单

完成配置后，请测试以下功能：

- [ ] 应用在菜单栏正确显示图标
- [ ] 点击图标能打开弹窗
- [ ] 登录功能正常
- [ ] 能够浏览题目列表
- [ ] 能够下载题目
- [ ] 每日一题功能正常
- [ ] 在 Xcode 右键菜单中能看到扩展
- [ ] "查看题目描述"功能正常
- [ ] "运行测试用例"功能正常
- [ ] "提交代码"功能正常

## 下一步

配置完成后，你可以：

1. 开始使用应用刷题
2. 根据需要自定义功能
3. 提交 Issue 报告问题
4. 贡献代码改进项目

---

如有问题，请查看主 README.md 或提交 Issue。

