Write-Host "======================================" -ForegroundColor Cyan
Write-Host "GitHub 令牌认证方式" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "请按以下步骤获取GitHub个人访问令牌：" -ForegroundColor Yellow
Write-Host ""
Write-Host "步骤1: 打开以下链接创建令牌" -ForegroundColor White
Write-Host "https://github.com/settings/tokens/new?scopes=repo" -ForegroundColor Cyan
Write-Host ""
Write-Host "步骤2: 在网页上" -ForegroundColor White
Write-Host "  - Note (名称): 随便填，比如 'code-quality-checker'" -ForegroundColor White
Write-Host "  - 勾选 'repo' 权限" -Foreground_color White
Write-Host "  - 点击 'Generate token' 或 '生成令牌'" -ForegroundColor White
Write-Host ""
Write-Host "步骤3: 复制生成的令牌（以 ghp_ 开头）" -ForegroundColor Yellow
Write-Host "  ！！！重要：令牌只会显示一次，请立即复制保存！！！" -ForegroundColor Red
Write-Host ""

$token = Read-Host "请粘贴你的GitHub令牌"

if (-not $token) {
    Write-Host "令牌不能为空，脚本退出。" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "正在验证令牌..." -ForegroundColor Yellow
$env:GITHUB_TOKEN = $token
$authResult = gh auth login -h github.com --with-token 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ 令牌验证成功！" -ForegroundColor Green
    Write-Host ""
    Write-Host "现在可以运行以下命令创建公共库了：" -ForegroundColor White
    Write-Host "  gh repo create code-quality-checker --public --source=. --push" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "✗ 令牌验证失败：" -ForegroundColor Red
    Write-Host $authResult
    Write-Host ""
    Write-Host "请确保：" -ForegroundColor Yellow
    Write-Host "  1. 令牌正确（以 ghp_ 开头）" -ForegroundColor White
    Write-Host "  2. 令牌在有效期内" -ForegroundColor White
    Write-Host "  3. 令牌有 repo 权限" -ForegroundColor White
}
