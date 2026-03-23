# Minesweeper

一个使用 SwiftUI 开发的跨平台扫雷游戏，同时支持 iOS 和 macOS。

## 功能特性

- 三种经典难度：初级（9x9，10 雷）、中级（16x16，40 雷）、高级（16x30，99 雷）
- 实时计时器和剩余地雷计数
- 第一次点击保证安全（不会踩雷）
- 自动展开空白区域（洪水填充算法）
- 胜负状态检测
- 自适应布局，支持滚动查看大棋盘

## 操作方式

### macOS
- 左键点击：揭开格子
- 右键点击：标记/取消旗帜

### iOS
- 点击格子：揭开
- 长按格子：标记/取消旗帜
- 底部切换按钮：在"揭开模式"和"标旗模式"之间切换

## 技术栈

- SwiftUI
- MVVM 架构
- 支持 iOS 和 macOS 双平台

## 项目结构

```
Minesweeper/
├ Models/
│   ├── Cell.swift          # 格子数据模型
│   ├── Difficulty.swift    # 难度枚举
│  └ GameBoard.swift     # 棋盘核心逻辑
├ ViewModels/
│  └ GameViewModel.swift # 游戏状态管理
├ Views/
│   ├── CellView.swift      # 单个格子视图
│   ├── HeaderView.swift    # 顶部信息栏
│  └ GameView.swift      # 游戏主视图
├ MinesweeperApp.swift    # App 入口
└ ContentView.swift       # 根视图
```

## 运行方式

1. 用 Xcode 打开 `Minesweeper.xcodeproj`
2. 选择目标平台（macOS 或 iOS 模拟器）
3. 点击运行按钮

## 上架准备

上架 App Store 前需要完成以下配置：

1. 在 Xcode 中设置你的 Development Team
2. 修改 `PRODUCT_BUNDLE_IDENTIFIER` 为你的唯一标识符
3. 在 `Assets.xcassets/AppIcon.appiconset` 中添加应用图标
4. 准备 App Store 截图和应用描述

## 许可证

MIT License
