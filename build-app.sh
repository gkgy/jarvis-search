#!/bin/bash

# JARVIS Search App Builder
# 打包脚本

set -e

APP_NAME="JARVIS-Search"
APP_BUNDLE="${APP_NAME}.app"
BUILD_DIR=".build/release"

echo "🏗️  构建 ${APP_NAME}..."

# 清理旧版本
rm -rf "${APP_BUNDLE}"

# 重新编译发布版本
swift build -c release

# 创建 App Bundle 结构
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

# 复制可执行文件
cp "${BUILD_DIR}/JARVIS-Menu" "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"

# 创建 Info.plist
cat > "${APP_BUNDLE}/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>JARVIS-Search</string>
    <key>CFBundleIdentifier</key>
    <string>com.jarvis.search</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>JARVIS Search</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# 创建 PkgInfo
echo "APPL????" > "${APP_BUNDLE}/Contents/PkgInfo"

# 设置权限
chmod +x "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"

echo "✅ 打包完成: ${APP_BUNDLE}"
echo ""
echo "📂 App 位置: $(pwd)/${APP_BUNDLE}"
echo ""
echo "🚀 启动方式:"
echo "   1. 双击 ${APP_BUNDLE} 运行"
echo "   2. 或执行: open ${APP_BUNDLE}"
echo ""
echo "📋 使用说明:"
echo "   - 菜单栏会出现 'cpu.fill' 图标"
echo "   - 点击图标打开搜索窗口"
echo "   - 支持文件: PDF, Office, 图片, CAD, 压缩包, 音视频等"
