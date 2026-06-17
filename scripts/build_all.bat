@echo off
cd /d "%~dp0.."
echo ========================================
echo Video2GIF Cross-platform Build Script
echo ========================================
echo.

set BUILD_DIR=build
set FFMPEG_VERSION=6.0

echo 1. 创建构建目录...
if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if not exist "%BUILD_DIR%\ffmpeg" mkdir "%BUILD_DIR%\ffmpeg"

echo 2. 下载 Windows 版 FFmpeg...
set FFMPEG_WIN_URL=https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip
set FFMPEG_WIN_ZIP=%BUILD_DIR%\ffmpeg\ffmpeg-win64.zip

if not exist "%FFMPEG_WIN_ZIP%" (
    echo 正在下载 Windows FFmpeg...
    powershell -Command "Invoke-WebRequest -Uri '%FFMPEG_WIN_URL%' -OutFile '%FFMPEG_WIN_ZIP%'"
)

echo 3. 解压 Windows FFmpeg...
powershell -Command "Expand-Archive -Path '%FFMPEG_WIN_ZIP%' -DestinationPath '%BUILD_DIR%\ffmpeg\win64' -Force"

echo 4. 复制 Windows FFmpeg 到 resources 目录...
copy /Y "%BUILD_DIR%\ffmpeg\win64\ffmpeg-master-latest-win64-gpl\bin\ffmpeg.exe" "resources\ffmpeg.exe"

echo 5. 构建 Windows 版本...
go build -o %BUILD_DIR%\video2gif-windows.exe .

echo 6. 构建 Linux 版本...
set GOOS=linux
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-linux .

echo 7. 构建 macOS 版本...
set GOOS=darwin
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-macos .

echo 8. 重置环境变量...
set GOOS=
set GOARCH=

echo.
echo ========================================
echo 构建完成!
echo ========================================
echo.
echo 生成的文件:
dir %BUILD_DIR%\video2gif-*

echo.
echo 注意: Linux 和 macOS 版本需要手动下载对应平台的 FFmpeg
echo 并放置在 resources 目录中才能构建完整的单文件版本

pause