Write-Host "======================================" -ForegroundColor Cyan
Write-Host "GitHub 认证设置" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "请选择登录方式：" -ForegroundColor Yellow
Write-Host "1. 使用浏览器登录（推荐）" -ForegroundColor White
Write-Host "2. 使用令牌登录" -ForegroundColor White
Write-Host ""
$choice = Read-Host "请输入选项 (1/2)"

if ($choice -eq "1") {
    Write-Host ""
    Write-Host "正在启动浏览器认证..." -ForegroundColor Yellow
    gh auth login -h github.com -w
} else {
    Write-Host ""
    Write-Host "请访问以下链接生成个人访问令牌：" -ForegroundColor Yellow
    Write-Host "https://github.com/settings/tokens/new?scopes=repo" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "令牌需要勾选 'repo' 权限" -ForegroundColor Yellow
    $token = Read-Host "请输入令牌"
    if ($token) {
        Write-Host ""
        Write-Host "正在验证令牌..." -ForegroundColor Yellow
        $env:GITHUB_TOKEN = $token
        gh auth login -h github.com --with-token
    }
}

Write-Host ""
Write-Host "检查认证状态..." -ForegroundColor Yellow
gh auth status
