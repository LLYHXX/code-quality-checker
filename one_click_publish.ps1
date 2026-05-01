param(
    [Parameter(Mandatory=$true)]
    [string]$Token
)

$ErrorActionPreference = "Stop"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "一键发布到GitHub公共库" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

$projectDir = "d:\code-quality-checker"
$githubUsername = "LLYHXX"
$repoName = "code-quality-checker"

Write-Host "GitHub用户: $githubUsername" -ForegroundColor White
Write-Host "仓库名称: $repoName" -ForegroundColor White
Write-Host "仓库类型: 公共库" -ForegroundColor Green
Write-Host ""

Set-Location $projectDir

Write-Host "[1/4] 验证GitHub令牌..." -ForegroundColor Yellow
$env:GITHUB_TOKEN = $Token
$authResult = gh auth login -h github.com --with-token 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ 令牌验证失败" -ForegroundColor Red
    Write-Host $authResult
    exit 1
}
Write-Host "✓ 令牌验证成功" -ForegroundColor Green

Write-Host ""
Write-Host "[2/4] 检查仓库是否存在..." -ForegroundColor Yellow
$repoExists = gh repo view "$githubUsername/$repoName" 2>$null

if ($repoExists) {
    Write-Host "  仓库已存在，将更新内容" -ForegroundColor Yellow
} else {
    Write-Host "  仓库不存在，将创建新仓库" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[3/4] 添加远程仓库地址..." -ForegroundColor Yellow
git remote remove origin 2>$null
git remote add origin "https://github.com/$githubUsername/$repoName.git"
Write-Host "✓ 远程仓库地址已添加" -ForegroundColor Green

Write-Host ""
Write-Host "[4/4] 推送代码到GitHub..." -ForegroundColor Yellow
git push -u origin master --force 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "🎉 发布成功！" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "仓库地址: https://github.com/$githubUsername/$repoName" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "✗ 推送失败，请检查错误信息" -ForegroundColor Red
    exit 1
}
