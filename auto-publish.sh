#!/bin/bash

# GitHub 全自动发布脚本
# 使用方法: ./auto-publish.sh

set -e

REPO_NAME="jarvis-search"
REPO_DESC="High-performance file search tool for macOS, inspired by Windows Everything"

echo "🚀 JARVIS Search 自动发布到 GitHub"
echo "=================================="
echo ""

# 检查是否有token文件
TOKEN_FILE="~/.github_token"
if [ -f "$TOKEN_FILE" ]; then
    GITHUB_TOKEN=$(cat "$TOKEN_FILE")
    echo "✅ 找到已保存的 Token"
else
    echo "🔐 请输入你的 GitHub Personal Access Token"
    echo "   （获取方式: https://github.com/settings/tokens/new 勾选 'repo' 权限）"
    echo ""
    echo -n "Token: "
    read -s GITHUB_TOKEN
    echo ""
    
    # 保存token供后续使用
    echo "$GITHUB_TOKEN" > ~/.github_token
    chmod 600 ~/.github_token
    echo "✅ Token 已安全保存到 ~/.github_token"
fi

echo ""
echo "📦 步骤1: 创建 GitHub 仓库..."

# 调用GitHub API创建仓库
RESPONSE=$(curl -s -X POST \
  -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO_NAME\",\"description\":\"$REPO_DESC\",\"private\":false}" 2>&1)

# 检查是否成功
if echo "$RESPONSE" | grep -q "\"message\":\"Repository creation is disabled\""; then
    echo "❌ 错误: 你的账号可能禁用了仓库创建"
    exit 1
elif echo "$RESPONSE" | grep -q "\"message\":\"Bad credentials\""; then
    echo "❌ 错误: Token 无效或已过期"
    rm ~/.github_token
    echo "   请重新运行脚本并输入正确的 Token"
    exit 1
elif echo "$RESPONSE" | grep -q "name already exists on this account"; then
    echo "⚠️  仓库已存在，跳过创建"
else
    echo "✅ 仓库创建成功!"
fi

echo ""
echo "📤 步骤2: 推送代码到 GitHub..."

cd ~/JARVIS-Control-Center

# 配置git使用token
git config credential.helper store

# 设置远程仓库（使用token的URL）
git remote remove origin 2>/dev/null || true
git remote add origin "https://gkgy:$GITHUB_TOKEN@github.com/gkgy/$REPO_NAME.git"

# 推送代码
if git push -u origin main; then
    echo ""
    echo "🎉 发布成功!"
    echo ""
    echo "📎 仓库地址:"
    echo "   https://github.com/gkgy/$REPO_NAME"
    echo ""
    echo "🔧 后续使用说明:"
    echo "   - 修改代码后运行: git push"
    echo "   - 查看状态: git status"
else
    echo ""
    echo "❌ 推送失败"
    echo "   可能原因: 网络问题或token权限不足"
    exit 1
fi
