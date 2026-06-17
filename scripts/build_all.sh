#!/bin/bash

cd "$(dirname "$0")/.."

echo "========================================"
echo "Video2GIF Cross-platform Build Script"
echo "========================================"
echo ""

BUILD_DIR="build"
FFMPEG_VERSION="6.0"

echo "1. 创建构建目录..."
mkdir -p "$BUILD_DIR/ffmpeg"

echo "2. 下载 macOS 版 FFmpeg..."
FFMPEG_MAC_URL="https://evermeet.cx/ffmpeg/ffmpeg-6.0.zip"
FFMPEG_MAC_ZIP="$BUILD_DIR/ffmpeg/ffmpeg-macos.zip"

if [ ! -f "$FFMPEG_MAC_ZIP" ]; then
    echo "正在下载 macOS FFmpeg..."
    curl -L "$FFMPEG_MAC_URL" -o "$FFMPEG_MAC_ZIP"
fi

echo "3. 解压 macOS FFmpeg..."
unzip -o "$FFMPEG_MAC_ZIP" -d "$BUILD_DIR/ffmpeg/macos"

echo "4. 复制 macOS FFmpeg 到 resources 目录..."
cp -f "$BUILD_DIR/ffmpeg/macos/ffmpeg" "resources/ffmpeg"

echo "5. 构建 macOS 版本..."
GOOS=darwin GOARCH=amd64 go build -o "$BUILD_DIR/video2gif-macos" .

echo "6. 构建 Linux 版本..."
GOOS=linux GOARCH=amd64 go build -o "$BUILD_DIR/video2gif-linux" .

echo "7. 构建 Windows 版本..."
GOOS=windows GOARCH=amd64 go build -o "$BUILD_DIR/video2gif-windows.exe" .

echo ""
echo "========================================"
echo "构建完成!"
echo "========================================"
echo ""
echo "生成的文件:"
ls -lh "$BUILD_DIR"/video2gif-*

echo ""
echo "注意: Windows 版本需要手动下载 Windows FFmpeg"
echo "并放置在 resources 目录中才能构建完整的单文件版本"