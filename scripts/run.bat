@echo off
cd /d "%~dp0.."
echo ========================================
echo Video to GIF Test
echo ========================================
echo.

echo 1. 基本转换
echo 输入: .vscode\Video_2026-06-16_140119.mp4
echo 输出: .vscode\output.gif
echo 参数: 默认 (宽度=480, 帧率=10, 质量=5)
echo.
.\video2gif.exe -i .vscode\Video_2026-06-16_140119.mp4 -o .vscode\output.gif

if %errorlevel% equ 0 (
    echo 转换成功!
) else (
    echo 转换失败!
    pause
    exit /b 1
)
echo.

echo 2. 高质量转换
echo 输入: .vscode\Video_2026-06-16_140119.mp4
echo 输出: .vscode\output_hq.gif
echo 参数: 宽度=640, 帧率=15, 质量=8
echo.
.\video2gif.exe -i .vscode\Video_2026-06-16_140119.mp4 -o .vscode\output_hq.gif -w 640 -f 15 -q 8

if %errorlevel% equ 0 (
    echo 转换成功!
) else (
    echo 转换失败!
    pause
    exit /b 1
)
echo.

echo 3. 截取片段
echo 输入: .vscode\Video_2026-06-16_140119.mp4
echo 输出: .vscode\output_clip.gif
echo 参数: 开始时间=00:00:05, 持续时间=3秒
echo.
.\video2gif.exe -i .vscode\Video_2026-06-16_140119.mp4 -o .vscode\output_clip.gif -s 00:00:05 -d 6

if %errorlevel% equ 0 (
    echo 转换成功!
) else (
    echo 转换失败!
    pause
    exit /b 1
)
echo.

echo ========================================
echo 验证完成!
echo ========================================
echo.
echo 生成的 GIF 文件:
dir *.gif

pause