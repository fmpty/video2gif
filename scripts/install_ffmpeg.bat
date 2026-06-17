@echo off
setlocal enabledelayedexpansion

echo ========================================
echo FFmpeg 自动安装脚本
echo ========================================
echo.

REM 设置安装目录
set "FFMPEG_DIR=%USERPROFILE%\ffmpeg"
set "FFMPEG_URL=https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"
set "ZIP_FILE=%TEMP%\ffmpeg.zip"

echo 安装目录: %FFMPEG_DIR%
echo.

REM 检查是否已安装
if exist "%FFMPEG_DIR%\bin\ffmpeg.exe" (
    echo FFmpeg 已安装在: %FFMPEG_DIR%
    echo.
    set /p REINSTALL="是否重新安装? (Y/N): "
    if /i "!REINSTALL!" neq "Y" (
        echo 使用现有 FFmpeg 安装
        goto :add_to_path
    )
)

REM 创建临时目录
echo 正在下载 FFmpeg...
echo.

REM 使用 PowerShell 下载
powershell -Command "& { Invoke-WebRequest -Uri '%FFMPEG_URL%' -OutFile '%ZIP_FILE%' -UseBasicParsing }"

if not exist "%ZIP_FILE%" (
    echo 下载失败，请检查网络连接
    pause
    exit /b 1
)

echo 下载完成
echo.

REM 解压文件
echo 正在解压 FFmpeg...
powershell -Command "& { Expand-Archive -Path '%ZIP_FILE%' -DestinationPath '%TEMP%\ffmpeg_temp' -Force }"

REM 查找解压后的文件夹
for /d %%d in ("%TEMP%\ffmpeg_temp\ffmpeg*") do (
    set "FFMPEG_TEMP_DIR=%%d"
    goto :found_temp_dir
)

:found_temp_dir
if not defined FFMPEG_TEMP_DIR (
    echo 解压失败
    pause
    exit /b 1
)

REM 移动到安装目录
echo 正在安装到: %FFMPEG_DIR%
if exist "%FFMPEG_DIR%" (
    rmdir /s /q "%FFMPEG_DIR%"
)
move "%FFMPEG_TEMP_DIR%" "%FFMPEG_DIR%"

REM 清理临时文件
del "%ZIP_FILE%"
rmdir /s /q "%TEMP%\ffmpeg_temp"

echo 安装完成
echo.

:add_to_path
echo ========================================
echo 添加到系统 PATH
echo ========================================
echo.

REM 检查是否已在 PATH 中
echo %PATH% | findstr /C:"%FFMPEG_DIR%\bin" >nul
if %errorlevel% equ 0 (
    echo FFmpeg 已在 PATH 中
    goto :test_ffmpeg
)

echo 需要将 FFmpeg 添加到系统 PATH
echo.
echo 方法 1: 手动添加 (推荐)
echo   1. 右键点击"此电脑" -^> 属性
echo   2. 高级系统设置 -^> 环境变量
echo   3. 在系统变量中找到 Path，点击编辑
echo   4. 添加新条目: %FFMPEG_DIR%\bin
echo   5. 重启命令行窗口
echo.
echo 方法 2: 使用脚本自动添加 (需要管理员权限)
echo.

set /p AUTO_ADD="是否使用脚本自动添加到 PATH? (Y/N): "
if /i "!AUTO_ADD!" equ "Y" (
    echo 正在添加到系统 PATH...
    setx PATH "%PATH%;%FFMPEG_DIR%\bin" /M
    if %errorlevel% equ 0 (
        echo 添加成功
        echo 请重启命令行窗口以使更改生效
    ) else (
        echo 添加失败，请使用管理员权限运行此脚本
    )
)

:test_ffmpeg
echo.
echo ========================================
echo 测试 FFmpeg
echo ========================================
echo.

"%FFMPEG_DIR%\bin\ffmpeg.exe" -version

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo 安装成功!
    echo ========================================
    echo FFmpeg 路径: %FFMPEG_DIR%\bin\ffmpeg.exe
    echo.
    echo 如果无法直接使用 ffmpeg 命令，请:
    echo 1. 重启命令行窗口
    echo 2. 或手动添加到 PATH 环境变量
) else (
    echo.
    echo 测试失败，请检查安装
)

echo.
pause