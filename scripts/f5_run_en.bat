@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
cd /d "%~dp0"

echo ========================================
echo Video to GIF - F5 Quick Run
echo ========================================
echo.

set INPUT_DIR=in
set OUTPUT_DIR=out

echo Input Dir: %INPUT_DIR%
echo Output Dir: %OUTPUT_DIR%
echo.

if not exist "%INPUT_DIR%" (
    echo ERROR: Input directory not found: %INPUT_DIR%
    pause
    exit /b 1
)

if not exist "%OUTPUT_DIR%" (
    mkdir "%OUTPUT_DIR%"
    echo Created output directory: %OUTPUT_DIR%
    echo.
)

echo Scanning for video files...
echo.

for %%f in (%INPUT_DIR%\*.mp4) do (
    echo Found: %%~nxf
    echo Converting...
    ..\video2gif.exe -i "%%f" -o "%OUTPUT_DIR%\%%~nf.gif"
    
    if !errorlevel! equ 0 (
        echo OK: %OUTPUT_DIR%\%%~nf.gif
    ) else (
        echo FAIL: %%~nxf
    )
    echo.
)

for %%f in (%INPUT_DIR%\*.avi) do (
    echo Found: %%~nxf
    echo Converting...
    ..\video2gif.exe -i "%%f" -o "%OUTPUT_DIR%\%%~nf.gif"
    
    if !errorlevel! equ 0 (
        echo OK: %OUTPUT_DIR%\%%~nf.gif
    ) else (
        echo FAIL: %%~nxf
    )
    echo.
)

for %%f in (%INPUT_DIR%\*.mov) do (
    echo Found: %%~nxf
    echo Converting...
    ..\video2gif.exe -i "%%f" -o "%OUTPUT_DIR%\%%~nf.gif"
    
    if !errorlevel! equ 0 (
        echo OK: %OUTPUT_DIR%\%%~nf.gif
    ) else (
        echo FAIL: %%~nxf
    )
    echo.
)

for %%f in (%INPUT_DIR%\*.flv) do (
    echo Found: %%~nxf
    echo Converting...
    ..\video2gif.exe -i "%%f" -o "%OUTPUT_DIR%\%%~nf.gif"
    
    if !errorlevel! equ 0 (
        echo OK: %OUTPUT_DIR%\%%~nf.gif
    ) else (
        echo FAIL: %%~nxf
    )
    echo.
)

for %%f in (%INPUT_DIR%\*.mkv) do (
    echo Found: %%~nxf
    echo Converting...
    ..\video2gif.exe -i "%%f" -o "%OUTPUT_DIR%\%%~nf.gif"
    
    if !errorlevel! equ 0 (
        echo OK: %OUTPUT_DIR%\%%~nf.gif
    ) else (
        echo FAIL: %%~nxf
    )
    echo.
)

echo ========================================
echo Batch conversion complete!
echo ========================================
echo.
echo Output files:
dir "%OUTPUT_DIR%\*.gif"

pause