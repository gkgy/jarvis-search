#!/bin/bash

# GitHub Publish Helper Script
# Usage: ./publish-to-github.sh

set -e

REPO_NAME="jarvis-search"
REPO_DESC="High-performance file search tool for macOS, inspired by Windows Everything"

echo "🚀 JARVIS Search GitHub 发布助手"
echo "================================"
echo ""

# Check if git is initialized
if [ ! -d ".git" ]; then
    echo "⚠️  未找到 Git 仓库，正在初始化..."
    git init
    git add .
    git commit -m "Initial commit"
fi

# Check if already has remote
if git remote get-url origin &>/dev/null; then
    echo "✅ 远程仓库已配置，直接推送..."
    git push -u origin main
    echo ""
    echo "🎉 推送完成！"
    echo "仓库地址: $(git remote get-url origin)"
    exit 0
fi

# Try GitHub CLI first
if command -v gh &>/dev/null; then
    echo "✅ 检测到 GitHub CLI"
    
    # Check if authenticated
    if gh auth status &>/dev/null; then
        echo "✅ 已登录 GitHub"
        echo ""
        echo "正在创建仓库并推送..."
        gh repo create "$REPO_NAME" \
            --public \
            --description "$REPO_DESC" \
            --source=. \
            --remote=origin \
            --push
        echo ""
        echo "🎉 发布成功！"
        echo "访问: https://github.com/$(gh api user -q .login)/$REPO_NAME"
    else
        echo "⚠️  未登录 GitHub，请运行: gh auth login"
        echo "   或使用下面的备用方法"
        echo ""
    fi
else
    echo "⚠️  未安装 GitHub CLI"
fi

# Fallback: manual method
echo "📋 备用方法 - 手动创建仓库:"
echo ""
echo "1. 打开 https://github.com/new"
echo "2. Repository name: $REPO_NAME"
echo "3. Description: $REPO_DESC"
echo "4. 选择 Public 或 Private"
echo "5. 不要勾选 'Initialize with README'"
echo "6. 点击 Create repository"
echo ""
echo "7. 复制页面上的 push 命令，或运行:"
echo "   git remote add origin https://github.com/你的用户名/$REPO_NAME.git"
echo "   git branch -M main"
echo "   git push -u origin main"
