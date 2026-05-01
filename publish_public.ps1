$ErrorActionPreference = "Continue"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "代码质量检测系统 - GitHub公共库发布" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

$projectDir = "d:\code-quality-checker"
$githubUsername = "LLYHXX"
$repoName = "code-quality-checker"

Write-Host "项目目录: $projectDir" -ForegroundColor White
Write-Host "GitHub用户: $githubUsername" -ForegroundColor White
Write-Host "仓库名称: $repoName" -ForegroundColor White
Write-Host "仓库类型: 公共库（所有人可见）" -ForegroundColor Yellow
Write-Host ""

Set-Location $projectDir

Write-Host "检查Git状态..." -ForegroundColor Yellow
$gitVersion = git --version 2>$null
if ($gitVersion) {
    Write-Host "✓ Git已安装: $gitVersion" -ForegroundColor Green
} else {
    Write-Host "✗ Git未安装，正在安装..." -ForegroundColor Red
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
}

Write-Host ""
Write-Host "检查GitHub CLI状态..." -ForegroundColor Yellow
$ghVersion = gh --version 2>$null
if ($ghVersion) {
    Write-Host "✓ GitHub CLI已安装: $ghVersion" -ForegroundColor Green
} else {
    Write-Host "✗ GitHub CLI未安装，正在安装..." -ForegroundColor Red
    winget install --id GitHub.cli -e --source winget --accept-package-agreements --accept-source-agreements
}

Write-Host ""
Write-Host "检查GitHub认证状态..." -ForegroundColor Yellow
$authStatus = gh auth status 2>&1
if ($authStatus -match "Logged in") {
    Write-Host "✓ GitHub已登录" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Yellow
    Write-Host "需要登录GitHub！" -ForegroundColor Yellow
    Write-Host "======================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请在浏览器中完成登录授权..." -ForegroundColor White
    gh auth login -h github.com -w

    Write-Host ""
    Write-Host "重新检查认证状态..." -ForegroundColor Yellow
    if (gh auth status 2>&1 | Select-String "Logged in") {
        Write-Host "✓ GitHub登录成功" -ForegroundColor Green
    } else {
        Write-Host "✗ GitHub登录失败，请重试" -ForegroundColor Red
        Write-Host ""
        Write-Host "或者手动访问: https://github.com/settings/tokens" -ForegroundColor Yellow
        Write-Host "生成令牌后，运行: gh auth login --with-token" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host ""
Write-Host "检查远程仓库是否存在..." -ForegroundColor Yellow
$repoCheck = gh repo view "$githubUsername/$repoName" 2>&1
if ($repoCheck -match "name:") {
    Write-Host "✓ 仓库已存在" -ForegroundColor Green
    $remoteExists = $true
} else {
    Write-Host "仓库不存在，将创建新公共库" -ForegroundColor Yellow
    $remoteExists = $false
}

if (-not $remoteExists) {
    Write-Host ""
    Write-Host "正在创建公共库..." -ForegroundColor Yellow
    gh repo create "$repoName" --public --source=. --push

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ 仓库创建成功" -ForegroundColor Green
    } else {
        Write-Host "✗ 仓库创建失败" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host ""
    Write-Host "添加远程仓库地址..." -ForegroundColor Yellow
    git remote remove origin 2>$null
    git remote add origin "https://github.com/$githubUsername/$repoName.git"

    Write-Host ""
    Write-Host "推送代码到GitHub..." -ForegroundColor Yellow
    git push -u origin master
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "🎉 发布成功！" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "仓库地址: https://github.com/$githubUsername/$repoName" -ForegroundColor Cyan
Write-Host "仓库类型: 公共库（所有人可见）" -ForegroundColor White
Write-Host ""
Write-Host "你可以使用以下命令克隆该仓库：" -ForegroundColor Yellow
Write-Host "  git clone https://github.com/$githubUsername/$repoName.git" -ForegroundColor Cyan
Write-Host ""
