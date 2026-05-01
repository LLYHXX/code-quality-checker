Write-Host "======================================" -ForegroundColor Cyan
Write-Host "代码质量检测系统 - GitHub发布脚本" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

$projectDir = "d:\code-quality-checker"
$githubUsername = Read-Host "请输入你的GitHub用户名"
$repoName = "code-quality-checker"

if (-not $githubUsername) {
    Write-Host "用户名不能为空，脚本退出。" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "正在检查Git安装状态..." -ForegroundColor Yellow

$gitVersion = git --version 2>$null
if (-not $gitVersion) {
    Write-Host "错误: 未检测到Git安装。" -ForegroundColor Red
    Write-Host "请先安装 Git for Windows: https://git-scm.com/download/win" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "安装后，请重新运行此脚本。" -ForegroundColor Cyan
    exit 1
}

Write-Host "检测到 Git: $gitVersion" -ForegroundColor Green
Write-Host ""

Write-Host "正在初始化Git仓库..." -ForegroundColor Yellow
Set-Location $projectDir
git init
git add .
git commit -m "Initial commit: 代码质量智能检测系统 v1.0"

Write-Host ""
Write-Host "正在创建GitHub仓库..." -ForegroundColor Yellow
gh repo create $repoName --public --source=. --push 2>$null

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "发布成功！🎉" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "仓库地址: https://github.com/$githubUsername/$repoName" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "请先通过以下命令认证GitHub:" -ForegroundColor Yellow
    Write-Host "  gh auth login" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "或者访问 https://github.com/new 手动创建仓库" -ForegroundColor Yellow
    Write-Host "然后手动执行以下命令:" -ForegroundColor Yellow
    Write-Host "  git remote add origin https://github.com/$githubUsername/$repoName.git" -ForegroundColor Cyan
    Write-Host "  git push -u origin master" -ForegroundColor Cyan
}
