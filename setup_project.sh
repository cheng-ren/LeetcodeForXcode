#!/bin/bash

# LeetCode Swift Extension 项目设置脚本
# 用于快速创建 Xcode 项目

set -e

echo "🚀 开始设置 LeetCode Swift Extension 项目..."

PROJECT_DIR="/Users/rencheng/Documents/GitHub/Leetcode_extension"
cd "$PROJECT_DIR"

echo "📁 项目目录: $PROJECT_DIR"

# 检查 Xcode 是否安装
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 错误: 未找到 Xcode，请先安装 Xcode"
    exit 1
fi

echo "✅ Xcode 已安装"

# 提示用户需要手动创建项目
cat << EOF

⚠️  重要提示：

由于 Xcode 项目文件结构复杂，需要手动在 Xcode 中创建项目。

请按照以下步骤操作：

1️⃣  创建 macOS App 项目
   - 打开 Xcode
   - File → New → Project
   - 选择 macOS → App
   - Product Name: LeetCodeSwift
   - Interface: SwiftUI
   - Language: Swift
   - Bundle Identifier: com.leetcode.swift
   - 保存到: $PROJECT_DIR

2️⃣  添加 Xcode Extension Target
   - 在项目中，File → New → Target
   - 选择 macOS → Xcode Source Editor Extension
   - Product Name: LeetCodeExtension
   - Bundle Identifier: com.leetcode.swift.extension

3️⃣  配置 App Group
   - 选择 LeetCodeSwift target
   - Signing & Capabilities → + Capability → App Groups
   - 添加: group.com.leetcode.swift
   - 对 LeetCodeExtension target 重复此步骤

4️⃣  添加现有源文件
   - 删除自动生成的 ContentView.swift 等文件
   - 将 Shared、LeetCodeSwift、LeetCodeExtension 文件夹拖入项目
   - 确保 "Copy items if needed" 未勾选
   - 确保 "Create groups" 已选中
   - 添加到正确的 target

5️⃣  配置 Build Settings
   - Deployment Target: macOS 12.0
   - Swift Language Version: Swift 5

6️⃣  替换 Info.plist 和 Entitlements
   - 使用项目中已创建的 Info.plist 文件
   - 使用项目中已创建的 .entitlements 文件

7️⃣  编译和运行
   - 选择 LeetCodeSwift scheme
   - 按 ⌘R 运行

📚 详细说明请参考 README.md

EOF

echo "✅ 项目结构和代码文件已准备就绪！"
echo "📖 请按照上述步骤在 Xcode 中完成项目配置"

