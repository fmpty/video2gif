# Video to GIF Example Script
# Usage: powershell -ExecutionPolicy Bypass -File convert_example.ps1

$ErrorActionPreference = "Stop"

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Join-Path $scriptPath ".."
$inputVideo = Join-Path $projectRoot ".vscode\Video_2026-06-16_140119.mp4"
$outputGif = Join-Path $projectRoot "output.gif"

# 检查视频文件是否存在
if (-not (Test-Path $inputVideo)) {
    Write-Host "错误: 视频文件不存在: $inputVideo" -ForegroundColor Red
    exit 1
}

# 检查 video2gif 工具是否存在
$video2gifPath = Join-Path $scriptPath "video2gif.exe"
if (-not (Test-Path $video2gifPath)) {
    Write-Host "错误: video2gif.exe 不存在，请先编译项目" -ForegroundColor Red
    Write-Host "运行: go build -o video2gif.exe ." -ForegroundColor Yellow
    exit 1
}

# 检查 ffmpeg 是否可用
$ffmpegLocal = Join-Path $scriptPath "ffmpeg\ffmpeg.exe"
$ffmpegUser = Join-Path $env:USERPROFILE "ffmpeg\bin\ffmpeg.exe"
$ffmpegSystem = Get-Command ffmpeg -ErrorAction SilentlyContinue

$ffmpegAvailable = $false
if (Test-Path $ffmpegLocal) {
    $ffmpegAvailable = $true
    Write-Host "使用本地 FFmpeg: $ffmpegLocal" -ForegroundColor Green
} elseif (Test-Path $ffmpegUser) {
    $ffmpegAvailable = $true
    Write-Host "使用用户 FFmpeg: $ffmpegUser" -ForegroundColor Green
} elseif ($ffmpegSystem) {
    $ffmpegAvailable = $true
    Write-Host "使用系统 FFmpeg: $($ffmpegSystem.Source)" -ForegroundColor Green
}

if (-not $ffmpegAvailable) {
    Write-Host "错误: 未找到 ffmpeg" -ForegroundColor Red
    Write-Host ""
    Write-Host "请选择安装方式:" -ForegroundColor Yellow
    Write-Host "1. 快速下载到本地目录 (推荐)" -ForegroundColor Gray
    Write-Host "2. 完整安装到用户目录" -ForegroundColor Gray
    Write-Host "3. 手动安装" -ForegroundColor Gray
    Write-Host ""
    
    $choice = Read-Host "请选择 (1/2/3)"
    
    switch ($choice) {
        "1" {
            Write-Host "正在快速下载 FFmpeg..." -ForegroundColor Yellow
            & "$scriptPath\download_ffmpeg.ps1"
            if ($LASTEXITCODE -ne 0) {
                exit 1
            }
        }
        "2" {
            Write-Host "正在完整安装 FFmpeg..." -ForegroundColor Yellow
            & "$scriptPath\install_ffmpeg.ps1"
            if ($LASTEXITCODE -ne 0) {
                exit 1
            }
        }
        "3" {
            Write-Host "请手动安装 FFmpeg:" -ForegroundColor Yellow
            Write-Host "1. 访问: https://ffmpeg.org/download.html" -ForegroundColor Gray
            Write-Host "2. 下载并解压到任意目录" -ForegroundColor Gray
            Write-Host "3. 将 bin 目录添加到 PATH" -ForegroundColor Gray
            exit 1
        }
        default {
            Write-Host "无效选择" -ForegroundColor Red
            exit 1
        }
    }
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "视频转 GIF 转换示例" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 示例 1: 基本转换
Write-Host "示例 1: 基本转换 (默认参数)" -ForegroundColor Green
Write-Host "输入: $inputVideo" -ForegroundColor Gray
Write-Host "输出: $outputGif" -ForegroundColor Gray
Write-Host ""

& $video2gifPath -i $inputVideo -o $outputGif

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 转换成功!" -ForegroundColor Green
    Write-Host "输出文件: $outputGif" -ForegroundColor Gray
} else {
    Write-Host "✗ 转换失败" -ForegroundColor Red
    exit 1
}

Write-Host ""

# 示例 2: 高质量转换
Write-Host "示例 2: 高质量转换" -ForegroundColor Green
$outputGifHQ = Join-Path $scriptPath "output_hq.gif"
Write-Host "参数: 宽度=640, 帧率=15, 质量=8" -ForegroundColor Gray
Write-Host ""

& $video2gifPath -i $inputVideo -o $outputGifHQ -w 640 -f 15 -q 8

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 高质量转换成功!" -ForegroundColor Green
    Write-Host "输出文件: $outputGifHQ" -ForegroundColor Gray
} else {
    Write-Host "✗ 转换失败" -ForegroundColor Red
}

Write-Host ""

# 示例 3: 截取片段
Write-Host "示例 3: 截取视频片段" -ForegroundColor Green
$outputGifClip = Join-Path $scriptPath "output_clip.gif"
Write-Host "参数: 从第5秒开始，持续3秒" -ForegroundColor Gray
Write-Host ""

& $video2gifPath -i $inputVideo -o $outputGifClip -s 00:00:05 -d 3

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 片段转换成功!" -ForegroundColor Green
    Write-Host "输出文件: $outputGifClip" -ForegroundColor Gray
} else {
    Write-Host "✗ 转换失败" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "所有转换完成!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "生成的 GIF 文件:" -ForegroundColor Yellow
Get-ChildItem -Path $scriptPath -Filter "*.gif" | ForEach-Object {
    $size = [math]::Round($_.Length / 1KB, 2)
    Write-Host "  - $($_.Name) ($size KB)" -ForegroundColor Gray
}