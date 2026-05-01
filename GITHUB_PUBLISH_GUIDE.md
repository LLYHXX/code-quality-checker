# GitHub 发布指南

## 方法一：使用 Git Bash（推荐）

### 1. 安装 Git for Windows

1. 访问 https://git-scm.com/download/win 下载安装包
2. 运行安装程序，选择默认配置即可
3. 安装完成后，重启终端

### 2. 初始化并推送到 GitHub

```bash
# 进入项目目录
cd d:/code-quality-checker

# 初始化 Git 仓库
git init

# 添加所有文件
git add .

# 提交代码
git commit -m "Initial commit: 代码质量智能检测系统 v1.0"

# 在 GitHub 上创建仓库后，添加远程仓库（替换 YOUR_USERNAME 为你的用户名）
git remote add origin https://github.com/YOUR_USERNAME/code-quality-checker.git

# 推送代码
git push -u origin master
```

## 方法二：使用 GitHub Desktop

### 1. 下载安装 GitHub Desktop

访问 https://desktop.github.com/ 下载安装

### 2. 发布步骤

1. 打开 GitHub Desktop
2. 点击 "File" → "Add Local Repository"
3. 选择 `d:\code-quality-checker` 文件夹
4. 点击 "Publish repository"
5. 填写仓库名称和描述
6. 点击 "Publish"

## 方法三：使用命令行（需要安装 GitHub CLI）

### 1. 安装 GitHub CLI

```powershell
winget install GitHub.cli
```

### 2. 认证

```bash
gh auth login
```

### 3. 创建仓库并推送

```bash
cd d:/code-quality-checker
gh repo create code-quality-checker --public --push
```

## 快速发布脚本

我已经为你创建了发布脚本，你可以直接双击运行：

**Windows PowerShell:**
```powershell
cd d:\code-quality-checker
.\publish_to_github.ps1
```

## 手动步骤清单

- [ ] 1. 安装 Git for Windows
- [ ] 2. 配置 Git 用户信息
  ```bash
  git config --global user.name "你的GitHub用户名"
  git config --global user.email "你的GitHub邮箱"
  ```
- [ ] 3. 在 GitHub 网站上创建新仓库（不要勾选 README）
- [ ] 4. 在终端中执行上述 git 命令
- [ ] 5. 刷新 GitHub 页面，确认代码已推送

## 验证发布成功

推送成功后，访问：
```
https://github.com/YOUR_USERNAME/code-quality-checker
```

你应该能看到所有代码文件。
