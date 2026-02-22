# GitHub 自动发布教程

> 学会使用 `github-publish` skill，一键将项目发布到GitHub

## 🎯 本教程目标

读完本教程，你将能够：
- ✅ 理解什么是GitHub Token
- ✅ 一键发布项目到GitHub
- ✅ 教别人使用这套流程

---

## 📚 前置知识

### 什么是GitHub？
GitHub是全球最大的代码托管平台，你可以：
- 存储代码（永不丢失）
- 分享项目（展示作品）
- 协作开发（团队合作）
- 建立个人品牌（技术影响力）

### 什么是GitHub Token？
想象Token是一把"钥匙"：
- 🔑 **传统方式**: 用户名 + 密码
- 🎫 **Token方式**: 一个长字符串（更安全）
- ✅ **优点**: 可以设置权限、随时撤销、不用暴露真实密码

---

## 🚀 三步发布法

### 第一步：获取GitHub Token（只需一次，永久使用）

**1. 打开Token创建页面**
```bash
open https://github.com/settings/tokens/new
```

**2. 填写信息**
| 字段 | 填写内容 |
|------|---------|
| **Note** | `JARVIS CLI`（随便写，自己能记住就行） |
| **Expiration** | `No expiration`（永不过期） |
| **Select scopes** | 勾选 `repo`（仓库访问权限） |

**3. 生成并复制Token**
- 点击绿色按钮 **Generate token**
- 复制生成的长串字符（格式：`ghp_xxxxxxxxxxxxxxxxxxxx`）
- ⚠️ **重要**: Token只显示一次，请妥善保存！

**图示：**
```
┌─────────────────────────────────────────┐
│  Note: JARVIS CLI                      │
│  Expiration: [No expiration ▼]          │
│                                         │
│  ☑ repo - Full control of private      │
│      repositories                       │
│                                         │
│  [Generate token]                       │
└─────────────────────────────────────────┘

生成后：
ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
↑ 复制这串字符
```

---

### 第二步：使用Skill发布项目

**场景A：首次发布新项目**

```bash
# 1. 进入你的项目目录
cd ~/JARVIS-Control-Center    # 换成你的项目路径

# 2. 运行自动发布脚本
~/.openclaw/workspace/skills/github-publish/auto-publish.sh

# 3. 按提示输入Token
🔐 请输入你的 GitHub Personal Access Token
Token: [粘贴你的Token，不会显示在屏幕上]

# 4. 等待完成
🎉 发布成功!
📎 仓库地址: https://github.com/gkgy/jarvis-search
```

**场景B：更新已有项目**

```bash
# 进入项目目录
cd ~/JARVIS-Control-Center

# 正常git操作
git add .
git commit -m "添加新功能"
git push

# Token已保存在钥匙串，无需再次输入！
```

---

### 第三步：验证发布成功

**方法1：浏览器查看**
```bash
open https://github.com/gkgy/jarvis-search
# 将 gkgy 换成你的GitHub用户名
# 将 jarvis-search 换成你的仓库名
```

**方法2：命令行验证**
```bash
curl -s https://api.github.com/repos/gkgy/jarvis-search | grep '"name"'
# 如果显示 "jarvis-search"，说明成功！
```

---

## 📖 如何教别人使用

### 一句话总结
> "去GitHub设置里创建一个Token，然后运行这个脚本，粘贴Token，完成！"

### 完整教学流程

**1. 准备工作**
```bash
# 确保对方有GitHub账号
open https://github.com/signup

# 确保安装了本skill（你已经在用，说明已安装）
ls ~/.openclaw/workspace/skills/github-publish/
```

**2. 给对方发这个教程**
直接转发本文档即可！

**3. 关键步骤强调**
- ⚠️ Token只显示一次，务必复制保存
- ⚠️ 首次发布需要先创建GitHub仓库（脚本会自动创建）
- ✅ Token保存在本地，安全且方便

**4. 常见问题预判**
| 问题 | 解答 |
|------|------|
| "Token是什么？" | 替代密码的钥匙，更安全 |
| "Token泄露怎么办？" | 在GitHub设置里删除重新生成 |
| "可以给别人用我的Token吗？" | 不建议，每个人应该有自己的 |
| "发布失败怎么办？" | 检查Token是否正确、网络是否正常 |

---

## 🔧 进阶操作

### 修改仓库为私有
编辑脚本，将 `--private` 改为 `false`:
```bash
# 在 auto-publish.sh 中找到这行
-d "{\"name\":\"$REPO_NAME\",\"description\":\"$REPO_DESC\",\"private\":false}"
# 改成
-d "{\"name\":\"$REPO_NAME\",\"description\":\"$REPO_DESC\",\"private\":true}"
```

### 删除已保存的Token
```bash
rm ~/.github_token
```

### 查看已配置的远程仓库
```bash
cd ~/你的项目
git remote -v
```

---

## 📝 总结

**核心流程：**
1. 获取GitHub Token（一次）
2. 运行自动脚本（一键）
3. 完成发布（永久）

**教学要点：**
- Token = 安全钥匙
- 脚本 = 自动化工具体
- 保存后 = 一劳永逸

**给新手的建议：**
- 不要怕失败，Token可以随时重新生成
- 先尝试发布测试项目，熟悉流程
- 有问题就查GitHub官方文档

---

## 📎 相关链接

- GitHub官网: https://github.com
- Token创建: https://github.com/settings/tokens/new
- Skill位置: `~/.openclaw/workspace/skills/github-publish/`

---

**祝你发布顺利！** 🚀
