# FFmpeg Auto-Install Script (PowerShell)
# Usage: powershell -ExecutionPolicy Bypass -File install_ffmpeg.ps1

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "FFmpeg Auto-Install Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Set installation directory
$FFMPEG_DIR = Join-Path $env:USERPROFILE "ffmpeg"
$FFMPEG_URL = "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"
$ZIP_FILE = Join-Path $env:TEMP "ffmpeg.zip"

Write-Host "Install Directory: $FFMPEG_DIR" -ForegroundColor Yellow
Write-Host ""

# Check if already installed
$FFMPEG_EXE = Join-Path $FFMPEG_DIR "bin\ffmpeg.exe"
if (Test-Path $FFMPEG_EXE) {
    Write-Host "FFmpeg already installed at: $FFMPEG_DIR" -ForegroundColor Green
    Write-Host ""
    $REINSTALL = Read-Host "Reinstall? (Y/N)"
    if ($REINSTALL -ne "Y" -and $REINSTALL -ne "y") {
        Write-Host "Using existing FFmpeg installation" -ForegroundColor Green
        goto AddToPath
    }
}

# Download FFmpeg
Write-Host "Downloading FFmpeg..." -ForegroundColor Yellow
Write-Host "URL: $FFMPEG_URL" -ForegroundColor Gray
Write-Host ""

try {
    Invoke-WebRequest -Uri $FFMPEG_URL -OutFile $ZIP_FILE -UseBasicParsing
    
    if (!(Test-Path $ZIP_FILE)) {
        throw "Download failed"
    }
    
    Write-Host "Download completed" -ForegroundColor Green
    Write-Host ""
    
    # Extract files
    Write-Host "Extracting FFmpeg..." -ForegroundColor Yellow
    $TEMP_DIR = Join-Path $env:TEMP "ffmpeg_temp"
    if (Test-Path $TEMP_DIR) {
        Remove-Item -Path $TEMP_DIR -Recurse -Force
    }
    
    Expand-Archive -Path $ZIP_FILE -DestinationPath $TEMP_DIR -Force
    
    # Find extracted directory
    $EXTRACTED_DIR = Get-ChildItem -Path $TEMP_DIR -Directory | Select-Object -First 1
    
    if (!$EXTRACTED_DIR) {
        throw "Extraction failed"
    }
    
    # Move to installation directory
    Write-Host "Installing to: $FFMPEG_DIR" -ForegroundColor Yellow
    if (Test-Path $FFMPEG_DIR) {
        Remove-Item -Path $FFMPEG_DIR -Recurse -Force
    }
    
    Move-Item -Path $EXTRACTED_DIR.FullName -Destination $FFMPEG_DIR
    
    # Cleanup temporary files
    Remove-Item -Path $ZIP_FILE -Force
    Remove-Item -Path $TEMP_DIR -Recurse -Force
    
    Write-Host "Installation completed" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host "Installation failed: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please try manual installation:" -ForegroundColor Yellow
    Write-Host "1. Visit: $FFMPEG_URL" -ForegroundColor Gray
    Write-Host "2. Download and extract to: $FFMPEG_DIR" -ForegroundColor Gray
    Write-Host "3. Add $FFMPEG_DIR\bin to PATH" -ForegroundColor Gray
    exit 1
}

:AddToPath
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Add to System PATH" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if already in PATH
$CURRENT_PATH = [Environment]::GetEnvironmentVariable("Path", "User")
if ($CURRENT_PATH -like "*$FFMPEG_DIR\bin*") {
    Write-Host "FFmpeg already in PATH" -ForegroundColor Green
    goto TestFFmpeg
}

Write-Host "Need to add FFmpeg to PATH" -ForegroundColor Yellow
Write-Host ""
Write-Host "Method 1: Manual Add (Recommended)" -ForegroundColor White
Write-Host "  1. Right-click 'This PC' -> Properties" -ForegroundColor Gray
Write-Host "  2. Advanced System Settings -> Environment Variables" -ForegroundColor Gray
Write-Host "  3. Find Path in User Variables, click Edit" -ForegroundColor Gray
Write-Host "  4. Add new entry: $FFMPEG_DIR\bin" -ForegroundColor Gray
Write-Host "  5. Restart command prompt" -ForegroundColor Gray
Write-Host ""
Write-Host "Method 2: Auto Add with Script" -ForegroundColor White
Write-Host ""

$AUTO_ADD = Read-Host "Auto add to PATH? (Y/N)"
if ($AUTO_ADD -eq "Y" -or $AUTO_ADD -eq "y") {
    Write-Host "Adding to user PATH..." -ForegroundColor Yellow
    
    $NEW_PATH = "$CURRENT_PATH;$FFMPEG_DIR\bin"
    [Environment]::SetEnvironmentVariable("Path", $NEW_PATH, "User")
    
    Write-Host "Added successfully" -ForegroundColor Green
    Write-Host "Please restart command prompt to apply changes" -ForegroundColor Yellow
}

:TestFFmpeg
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test FFmpeg" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$FFMPEG_TEST = Join-Path $FFMPEG_DIR "bin\ffmpeg.exe"
if (Test-Path $FFMPEG_TEST) {
    & $FFMPEG_TEST -version
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "Installation Successful!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "FFmpeg Path: $FFMPEG_TEST" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "If ffmpeg command not available, please:" -ForegroundColor Yellow
        Write-Host "1. Restart command prompt" -ForegroundColor Gray
        Write-Host "2. Or manually add to PATH environment variable" -ForegroundColor Gray
    } else {
        Write-Host ""
        Write-Host "Test failed, please check installation" -ForegroundColor Red
    }
} else {
    Write-Host "FFmpeg not found at: $FFMPEG_TEST" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter to exit"