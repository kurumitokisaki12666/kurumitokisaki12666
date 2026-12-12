# 用法：在 kurumitokisaki12666 目录里执行  pwsh .\push.ps1
# 前提：已在本机登录过 GitHub（Git Credential Manager 会弹窗让你授权一次）

$ErrorActionPreference = 'Stop'
$user = 'kurumitokisaki12666'
$remote = "https://github.com/$user/$user.git"

Write-Host "==> 检查仓库是否已在 GitHub 上创建 ..." -ForegroundColor Cyan
try {
    $resp = Invoke-WebRequest -Uri "https://api.github.com/repos/$user/$user" -UseBasicParsing -ErrorAction Stop
    Write-Host "    已存在，继续。" -ForegroundColor Green
} catch {
    Write-Host "    ✗ 仓库还不存在！先去做这一步：" -ForegroundColor Yellow
    Write-Host "      1. 打开 https://github.com/new" -ForegroundColor Yellow
    Write-Host "      2. Repository name 填 $user" -ForegroundColor Yellow
    Write-Host "      3. 选 Public，不要勾任何初始化文件，点 Create repository" -ForegroundColor Yellow
    Write-Host "      4. 回来重新运行本脚本" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path '.git')) {
    Write-Host "==> git init" -ForegroundColor Cyan
    git init -b main | Out-Null
}

Write-Host "==> 暂存并提交" -ForegroundColor Cyan
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    git -c user.name=$user -c user.email="$user@users.noreply.github.com" `
        commit -m "docs: 初始化个人主页 README" | Out-Null
    Write-Host "    已提交。" -ForegroundColor Green
} else {
    Write-Host "    没有改动，跳过提交。" -ForegroundColor Yellow
}

$existing = git remote 2>$null
if ($existing -contains 'origin') {
    git remote set-url origin $remote
} else {
    git remote add origin $remote
}

Write-Host "==> 推送到 $remote" -ForegroundColor Cyan
git push -u origin main

Write-Host ""
Write-Host "✅ 完成。打开 https://github.com/$user 查看效果。" -ForegroundColor Green
Write-Host "   别忘了：Settings → Actions → General → Workflow permissions 选 Read and write，蛇动画才会生成。" -ForegroundColor DarkGray
