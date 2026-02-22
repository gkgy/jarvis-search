#!/bin/bash

echo "🚀 开始推送到 GitHub..."
echo ""

cd ~/JARVIS-Control-Center

echo "1. 检查远程仓库..."
git remote -v
echo ""

echo "2. 开始推送（请在提示时输入 Token）..."
echo "   Username: gkgy"
echo "   Password: [你的 GitHub Token]"
echo ""
git push -u origin main

echo ""
if [ $? -eq 0 ]; then
    echo "✅ 推送成功！"
    echo ""
    echo "🎉 访问你的仓库:"
    echo "   https://github.com/gkgy/jarvis-search"
else
    echo "❌ 推送失败，请检查:"
    echo "   - GitHub Token 是否正确"
    echo "   - 仓库 https://github.com/gkgy/jarvis-search 是否已创建"
fi
