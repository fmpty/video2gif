@echo off
chcp 65001 >nul
cd /d "%~dp0.."

echo ========================================
echo Video2GIF - Build All Platforms
echo ========================================
echo.

set BUILD_DIR=build
if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"

echo [1/3] Building Windows...
set GOOS=windows
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-windows.exe .

echo [2/3] Building Linux...
set GOOS=linux
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-linux .

echo [3/3] Building macOS...
set GOOS=darwin
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-macos .

set GOOS=
set GOARCH=

echo.
echo ========================================
echo Build Complete!
echo ========================================
echo.
echo Output:
dir %BUILD_DIR%\video2gif-*

echo.
echo Notes:
echo - Windows: FFmpeg embedded, ready to use
echo - Linux/macOS: Requires system FFmpeg
echo.
pause