# 快速开始指南

这是一个精简的快速开始指南，帮助你在 5-10 分钟内完成项目配置。

## 前提条件

- ✅ macOS 12.0+
- ✅ Xcode 14.0+
- ✅ Apple Developer 账号

## 5 步快速配置

### 步骤 1: 在 Xcode 中创建项目（2分钟）

1. 打开 Xcode → File → New → Project
2. 选择 **macOS** → **App**
3. 配置：
   - Product Name: `LeetCodeSwift`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - 保存到: `/Users/rencheng/Documents/GitHub/Leetcode_extension`

### 步骤 2: 添加 Extension Target（1分钟）

1. File → New → Target
2. 选择 **macOS** → **Xcode Source Editor Extension**
3. Product Name: `LeetCodeExtension`
4. 点击 Activate

### 步骤 3: 配置 App Groups（1分钟）

**对于 LeetCodeSwift 和 LeetCodeExtension 两个 target：**

1. 选择 target → Signing & Capabilities
2. 点击 + Capability → 添加 **App Groups**
3. 添加 group: `group.com.leetcode.swift`

### 步骤 4: 导入源代码（2分钟）

1. **删除**自动生成的文件：
   - `LeetCodeSwiftApp.swift`
   - `ContentView.swift`
   - Extension 中的默认文件

2. **拖入** `Shared` 文件夹：
   - ✅ Create groups
   - ❌ Copy items if needed
   - ✅ 勾选两个 target

3. **拖入** `LeetCodeSwift/App`, `Views`, `ViewModels` 到 LeetCodeSwift target

4. **拖入** `LeetCodeExtension/*.swift` 到 LeetCodeExtension target

### 步骤 5: 编译运行（1分钟）

1. 选择 **LeetCodeSwift** scheme
2. 按 **⌘R** 运行
3. 菜单栏应该出现 LeetCode 图标 ✅

## 启用 Extension

1. 系统偏好设置 → Extensions → Xcode Source Editor
2. 勾选 **LeetCode Extension**
3. 重启 Xcode

## 测试

- 点击菜单栏图标 → 应该看到登录界面
- 在 Xcode 中右键 → 应该看到 LeetCode Extension 菜单

## 遇到问题？

- 📖 查看详细的 [SETUP_GUIDE.md](SETUP_GUIDE.md)
- 🏗 查看项目结构 [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md)
- 📚 查看完整文档 [README.md](README.md)

---

配置成功！开始刷题吧 🚀

