# JARVIS Search

> 一个专为 macOS 设计的高性能文件搜索工具，灵感来自 Windows Everything，但更适合 Mac。

![macOS](https://img.shields.io/badge/macOS-13.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ 特性

- ⚡ **极速搜索** - SQLite 索引，毫秒级响应，支持 10 万+ 文件
- 🔍 **全文搜索** - 支持文件名和文件内容搜索（需安装 ripgrep）
- 📁 **多类型支持** - PDF、Office、图片、CAD、压缩包、音视频等
- 🎯 **智能分类** - 按类型自动分类（文档、代码、数据、脚本等）
- 🔄 **自动更新** - 文件变化自动检测，索引实时更新
- 🖥️ **菜单栏常驻** - 随时呼出，不占用 Dock 位置

## 📦 支持的文件类型

| 类别 | 格式 |
|------|------|
| 📄 PDF | pdf |
| 📊 Office/WPS | xls, xlsx, xlsm, ppt, pptx, wps, wpt, et, ett |
| 🖼️ 图片 | jpg, png, gif, webp, heic, svg, bmp, tiff |
| 📐 CAD | dwg, dxf, dwt |
| 🗜️ 压缩 | zip, rar, 7z, tar, gz |
| 🎬 音视频 | mp3, mp4, mov, avi, mkv, wav |
| 🗄️ 数据库 | sql, db, sqlite |
| 📝 文档 | md, txt, doc, docx |
| 💻 代码 | swift, py, js, ts, html, json, yaml |

## 🚀 安装

### 方式 1：下载 Release
1. 从 [Releases](https://github.com/gkgy/jarvis-search/releases) 下载最新版本（暂未发布，请使用方式2源码编译）
2. 将 `JARVIS-Search.app` 拖到 **应用程序** 文件夹
3. 双击运行

### 方式 2：源码编译
```bash
git clone https://github.com/gkgy/jarvis-search.git
cd jarvis-search
./build-app.sh
```

**首次运行可能需要：**
```bash
# 移除 macOS 的安全限制
xattr -cr /Applications/JARVIS-Search.app
```

## 📖 使用方法

### 基本操作

| 操作 | 方式 |
|------|------|
| 打开搜索 | 点击菜单栏 `cpu.fill` 图标 |
| 关闭窗口 | 点击 X 按钮 或按 `Esc` |
| 退出应用 | 右键图标 → 退出 或按 `⌘+Q` |
| 快捷键 | `⌘+⇧+J`（可自定义） |

### 搜索技巧

- **模糊匹配**：输入关键词即可，支持拼音首字母
- **按类型筛选**：点击顶部的「全部」「文档」「代码」等标签
- **快速预览**：点击文件直接打开
- **右键菜单**：显示文件位置 / 复制路径 / 复制文件名

## ⚙️ 添加 Home 文件夹（整盘搜索）

**默认只索引常用文件夹（文档、桌面、下载等），如需搜索整个 Home 目录：**

### 方法一：设置中添加（推荐）

1. 打开 JARVIS Search，点击搜索框右侧的 **⚙️ 设置按钮**
2. 在「搜索路径」区域，点击底部的 **「+ Home」** 按钮
   <br><img src="screenshots/settings-home.png" width="400">
3. 点击 **「重建索引」** 等待完成

### 方法二：手动添加

1. 打开设置窗口
2. 在「路径名称」输入：`Home`
3. 在「文件夹路径」输入：`~`
4. 点击 **添加**
5. 点击 **重建索引**

### ⚠️ 注意事项

添加 Home 文件夹后：
- **首次索引较慢**（取决于文件数量，通常 1-5 分钟）
- **跳过目录**：自动跳过 `node_modules`、`.git`、`CloudStorage`、`OneDrive` 等目录以提升性能
- **内存占用**：索引 10 万文件约占用 50MB 内存
- **存储占用**：数据库文件 `~/.jarvis_search.db` 约 20-100MB

### 自定义跳过目录

如果某些目录不想被索引（如大文件目录）：

1. 打开设置
2. 点击「跳过目录」旁的 **编辑**
3. 添加目录名称，如：`Movies`、`VirtualBox VMs`

## 🛠️ 开发

### 技术栈
- Swift 5.9
- SwiftUI
- SQLite3（原生，无第三方依赖）
- FSEvents（文件监控）

### 项目结构
```
JARVIS-Menu/
├── JARVIS_MenuApp.swift    # 应用入口 + 菜单栏
├── SearchView.swift        # 搜索界面
├── SearchManager.swift     # 搜索逻辑 + SQLite
└── Info.json
```

### 构建
```bash
swift build -c release
./build-app.sh
```

## 📝 更新日志

### v1.0.0 (2024-02-21)
- ✨ 首次发布
- ⚡ SQLite 高性能索引
- 🔍 支持 20+ 文件类型
- 🔄 自动文件监控
- 🖥️ 菜单栏常驻

## 🤝 贡献

欢迎提交 Issue 和 PR！

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE)

---

<p align="center">Made with ❤️ for macOS users</p>
