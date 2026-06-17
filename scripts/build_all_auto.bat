@echo off
chcp 65001 >nul
cd /d "%~dp0.."

echo ========================================
echo Video2GIF - Auto Build Script
echo ========================================
echo.

set BUILD_DIR=build
set RES_DIR=resources

if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if not exist "%RES_DIR%\ffmpeg\windows" mkdir "%RES_DIR%\ffmpeg\windows"
if not exist "%RES_DIR%\ffmpeg\linux" mkdir "%RES_DIR%\ffmpeg\linux"
if not exist "%RES_DIR%\ffmpeg\darwin" mkdir "%RES_DIR%\ffmpeg\darwin"

echo Step 1: Download Windows FFmpeg...
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip' -OutFile '%BUILD_DIR%\ffmpeg-win.zip'"

echo Step 2: Extract Windows FFmpeg...
powershell -Command "Expand-Archive -Path '%BUILD_DIR%\ffmpeg-win.zip' -DestinationPath '%BUILD_DIR%\win' -Force"

echo Step 3: Copy Windows FFmpeg...
copy /Y "%BUILD_DIR%\win\ffmpeg-master-latest-win64-gpl\bin\ffmpeg.exe" "%RES_DIR%\ffmpeg\windows\ffmpeg.exe"

echo.
echo Step 4: Download Linux FFmpeg...
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz' -OutFile '%BUILD_DIR%\ffmpeg-linux.tar.xz'"

echo Step 5: Extract Linux FFmpeg...
powershell -Command "Expand-Archive -Path '%BUILD_DIR%\ffmpeg-linux.tar.xz' -DestinationPath '%BUILD_DIR%\linux' -Force"

echo Step 6: Copy Linux FFmpeg...
copy /Y "%BUILD_DIR%\linux\ffmpeg-master-latest-linux64-gpl\bin\ffmpeg" "%RES_DIR%\ffmpeg\linux\ffmpeg"

echo.
echo Step 7: Download macOS FFmpeg...
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-macos64-gpl.tar.xz' -OutFile '%BUILD_DIR%\ffmpeg-mac.tar.xz'"

echo Step 8: Extract macOS FFmpeg...
powershell -Command "Expand-Archive -Path '%BUILD_DIR%\ffmpeg-mac.tar.xz' -DestinationPath '%BUILD_DIR%\mac' -Force"

echo Step 9: Copy macOS FFmpeg...
copy /Y "%BUILD_DIR%\mac\ffmpeg-master-latest-macos64-gpl\bin\ffmpeg" "%RES_DIR%\ffmpeg\darwin\ffmpeg"

echo.
echo ========================================
echo Building...
echo ========================================
echo.

echo Build Windows...
set GOOS=windows
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-windows.exe .

echo Build Linux...
set GOOS=linux
set GOARCH=amd64
go build -o %BUILD_DIR%\video2gif-linux .

echo Build macOS...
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
dir %BUILD_DIR%\video2gif-*

pause