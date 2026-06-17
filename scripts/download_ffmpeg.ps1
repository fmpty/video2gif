# Quick FFmpeg Download Script
# Downloads FFmpeg to local directory for video2gif

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Quick FFmpeg Download" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Create ffmpeg directory
$FFMPEG_DIR = Join-Path $PSScriptRoot "ffmpeg"
if (!(Test-Path $FFMPEG_DIR)) {
    New-Item -ItemType Directory -Path $FFMPEG_DIR | Out-Null
}

Write-Host "Download directory: $FFMPEG_DIR" -ForegroundColor Yellow
Write-Host ""

# Download URL
$FFMPEG_URL = "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"
$ZIP_FILE = Join-Path $env:TEMP "ffmpeg_quick.zip"

Write-Host "Downloading FFmpeg..." -ForegroundColor Yellow
Write-Host "URL: $FFMPEG_URL" -ForegroundColor Gray
Write-Host ""

try {
    # Download
    Invoke-WebRequest -Uri $FFMPEG_URL -OutFile $ZIP_FILE -UseBasicParsing
    
    if (!(Test-Path $ZIP_FILE)) {
        throw "Download failed"
    }
    
    Write-Host "Download completed" -ForegroundColor Green
    Write-Host ""
    
    # Extract
    Write-Host "Extracting FFmpeg..." -ForegroundColor Yellow
    $TEMP_DIR = Join-Path $env:TEMP "ffmpeg_quick_temp"
    if (Test-Path $TEMP_DIR) {
        Remove-Item -Path $TEMP_DIR -Recurse -Force
    }
    
    Expand-Archive -Path $ZIP_FILE -DestinationPath $TEMP_DIR -Force
    
    # Find and copy ffmpeg.exe
    $EXTRACTED_DIR = Get-ChildItem -Path $TEMP_DIR -Directory | Select-Object -First 1
    $FFMPEG_SOURCE = Join-Path $EXTRACTED_DIR.FullName "bin\ffmpeg.exe"
    
    if (!(Test-Path $FFMPEG_SOURCE)) {
        throw "ffmpeg.exe not found in extracted files"
    }
    
    # Copy to local directory
    Copy-Item -Path $FFMPEG_SOURCE -Destination $FFMPEG_DIR -Force
    
    # Cleanup
    Remove-Item -Path $ZIP_FILE -Force
    Remove-Item -Path $TEMP_DIR -Recurse -Force
    
    Write-Host "FFmpeg installed successfully!" -ForegroundColor Green
    Write-Host "Location: $FFMPEG_DIR\ffmpeg.exe" -ForegroundColor Yellow
    Write-Host ""
    
    # Test
    Write-Host "Testing FFmpeg..." -ForegroundColor Yellow
    & "$FFMPEG_DIR\ffmpeg.exe" -version
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "Ready to use video2gif!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Example usage:" -ForegroundColor Yellow
        Write-Host ".\video2gif.exe -i .vscode\Video_2026-06-16_140119.mp4 -o output.gif" -ForegroundColor Gray
    } else {
        Write-Host ""
        Write-Host "Test failed" -ForegroundColor Red
    }
    
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Manual download:" -ForegroundColor Yellow
    Write-Host "1. Visit: $FFMPEG_URL" -ForegroundColor Gray
    Write-Host "2. Extract and copy bin/ffmpeg.exe to: $FFMPEG_DIR" -ForegroundColor Gray
}

Write-Host ""
Read-Host "Press Enter to exit"