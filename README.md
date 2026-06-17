# Video2GIF - 跨平台视频转 GIF 工具

一个基于 Go 和 FFmpeg 的跨平台视频转 GIF 命行工具，支持拖放视频文件直接转换。

## 功能特性

- ✅ **拖放转换** - 直接将视频文件拖放到可执行文件上即可转换
- ✅ **自动输出** - 输出 GIF 与原视频同名，保存在同一目录
- ✅ **高质量转换** - 智能调色板生成，优化 GIF 质量
- ✅ **灵活参数** - 支持自定义分辨率、帧率、质量等
- ✅ **片段截取** - 支持截取视频的特定时间段
- ✅ **跨平台** - 支持 Windows、Linux、macOS

## 平台说明

### Windows 版本
- ✅ **单文件运行** - 已内嵌 FFmpeg，无需安装任何依赖
- 直接拖放视频文件到 `video2gif.exe` 即可转换
- 文件大小约 73MB（包含 FFmpeg）

### Linux/macOS 版本
- ⚠️ **需要 FFmpeg** - 需要系统已安装 FFmpeg
- 文件大小约 4MB
- 安装 FFmpeg：
  ```bash
  # Ubuntu/Debian
  sudo apt-get install ffmpeg
  
  # macOS
  brew install ffmpeg
  ```

## 快速开始

### Windows - 拖放转换（最简单）

直接将视频文件拖放到 `video2gif.exe` 上，即可自动转换：

```
拖放 video.mp4 → 生成 video.gif
```

### 命令行转换

```powershell
# 基本转换
.\video2gif.exe input.mp4

# 指定输出文件
.\video2gif.exe input.mp4 -o output.gif

# 高质量转换
.\video2gif.exe input.mp4 -o output.gif -w 640 -f 15 -q 8

# 截取片段
.\video2gif.exe input.mp4 -o output.gif -s 00:00:10 -d 5
```

## 参数说明

| 参数 | 简写 | 说明 | 默认值 | 示例 |
|------|------|------|--------|------|
| `--input` | `-i` | 输入视频文件路径（可选，支持拖放） | - | `-i video.mp4` |
| `--output` | `-o` | 输出 GIF 文件路径 | 自动生成 | `-o output.gif` |
| `--width` | `-w` | 输出 GIF 宽度（像素） | 480 | `-w 640` |
| `--height` | `-H` | 输出 GIF 高度（像素，0 表示自动） | 0 | `-H 360` |
| `--fps` | `-f` | 输出 GIF 帧率 | 10 | `-f 15` |
| `--quality` | `-q` | 输出质量（1-10，数字越大质量越好） | 5 | `-q 8` |
| `--start` | `-s` | 开始时间（格式：HH:MM:SS） | - | `-s 00:00:10` |
| `--duration` | `-d` | 持续时间（秒） | - | `-d 5` |
| `--palette` | `-p` | 自定义调色板路径 | - | `-p palette.png` |

## 使用示例

### 基本转换

```powershell
.\video2gif.exe video.mp4
# 输出：video.gif
```

### 指定输出文件

```powershell
.\video2gif.exe video.mp4 -o mygif.gif
# 输出：mygif.gif
```

### 高质量转换

```powershell
.\video2gif.exe video.mp4 -o high_quality.gif -w 800 -f 20 -q 10
# 参数：宽度800px，帧率20fps，质量10（最高）
```

### 截取视频片段

```powers洒
# 从第10秒开始，持续5秒
.\video2gif.exe video.mp4 -o clip.gif -s 00:00:10 -d 5

# 从第30秒开始，持续10秒
.\video2gif.exe video.mp4 -o clip2.gif -s 00:00:30 -d 10
```

### 自定义尺寸

```powershell
# 固定宽度，高度自动
.\video2gif.exe video.mp4 -o size1.gif -w 640

# 固定宽度和高度
.\video2gif.exe video.mp4 -o size2.gif -w 640 -H 360

# 小尺寸（适合网络传输）
.\video2gif.exe video.mp4 -o small.gif -w 320 -f 8 -q 4
```

### 批量转换

```powershell
# 批量转换当前目录所有 mp4 文件
foreach ($f in *.mp4) { .\video2gif.exe $f }

# 批量转换并指定输出目录
foreach ($f in *.mp4) { .\video2gif.exe $f -o "output\$($f.BaseName).gif" }
```

## 支持的视频格式

- MP4
- AVI
- MOV
- FLV
- MKV
- WebM
- WMV
- MPEG
- MPG

## 质量参数说明

质量参数（`-q`）影响 GIF 的颜色深度和抖动效果：

| 质量值 | 效果 | 适用场景 |
|--------|------|----------|
| 1-3 | 低质量，文件小 | 快速预览、网络传输 |
| 4-6 | 中等质量 | 一般用途 |
| 7-8 | 高质量 | 演示、分享 |
| 9-10 | 最高质量，文件大 | 精美展示 |

## 帧率建议

不同场景的帧率建议：

| 用途 | 推荐帧率 | 说明 |
|------|----------|------|
| 网络传输 | 5-8 fps | 文件小，加载快 |
| 一般展示 | 10-15 fps | 流畅度和大小平衡 |
| 高质量展示 | 20-30 fps | 流畅度高，文件较大 |
| 动作场景 | 15-25 fps | 保证动作流畅 |

## 尺寸建议

常见尺寸推荐：

| 尺寸 | 适用场景 |
|------|----------|
| 320px | 小图标、表情包 |
| 480px | 一般用途（默认） |
| 640px | 高清展示 |
| 800px+ | 大尺寸展示 |

## 技术原理

本工具使用以下技术：

1. **智能调色板生成** - 使用 FFmpeg 的 palettegen 生成优化的颜色调色板
2. **高质量缩放** - 使用 Lanczos 算法进行图像缩放
3. **Bayer 抖动** - 使用 Bayer 矩阵抖动提高图像质量
4. **资源嵌入** - 将 FFmpeg 嵌入到可执行文件中，无需外部依赖

## 构建说明

### 快速构建（当前平台）

```powershell
# Windows
go build -o video2gif.exe .

# Linux/macOS
go build -o video2gif .
```

### 跨平台构建

#### Windows 构建（单文件版本）
```powershell
# 确保已将 ffmpeg.exe 放在 resources 目录中
go build -o video2gif.exe .
```

#### Linux/macOS 构建（需要系统 FFmpeg）
```bash
# Linux
GOOS=linux GOARCH=amd64 go build -o video2gif-linux .

# macOS
GOOS=darwin GOARCH=amd64 go build -o video2gif-macos .

# Windows
GOOS=windows GOARCH=amd64 go build -o video2gif.exe .
```

### 使用构建脚本

#### Windows
```powershell
.\build_all.bat
```

#### Linux/macOS
```bash
chmod +x build_all.sh
./build_all.sh
```

## 注意事项

1. **平台差异**
   - Windows 版本：已内嵌 FFmpeg，单文件运行
   - Linux/macOS 版本：需要系统安装 FFmpeg

2. **文件大小** - GIF 文件可能较大，建议使用适当的参数控制大小

3. **转换时间** - 转换时间取决于视频长度和参数设置

4. **内存使用** - 处理大视频文件时可能需要较多内存

5. **临时文件** - 转换过程中会生成临时调色板文件，完成后自动删除

## 常见问题

### Q: Windows 版本需要安装 FFmpeg 吗？

A: 不需要。Windows 版本已将 FFmpeg 内嵌，单文件即可运行。

### Q: Linux/macOS 版本需要安装 FFmpeg 吗？

A: 需要。请先安装 FFmpeg：
```bash
# Ubuntu/Debian
sudo apt-get install ffmpeg

# macOS
brew install ffmpeg

# CentOS/RHEL
sudo yum install ffmpeg
```

### Q: 转换后的 GIF 文件太大怎么办？

A: 可以尝试以下方法减小文件大小：
- 降低宽度：`-w 320`
- 降低帧率：`-f 8`
- 降低质量：`-q 3`
- 缩短持续时间：`-d 3`

### Q: 如何提高 GIF 质量？

A: 可以尝试以下方法提高质量：
- 增加宽度：`-w 800`
- 增加帧率：`-f 20`
- 提高质量：`-q 10`

### Q: 支持哪些视频格式？

A: 支持所有 FFmpeg 支持的格式，包括 MP4、AVI、MOV、FLV、MKV、WebM、WMV、MPEG 等。

### Q: 如何构建真正的跨平台单文件版本？

A: 需要为每个平台准备对应的 FFmpeg 二进制文件：
- Windows: `resources/ffmpeg.exe`
- Linux: `resources/ffmpeg`
- macOS: `resources/ffmpeg`

然后使用构建脚本：
```powershell
# Windows
.\build_all.bat

# Linux/macOS
chmod +x build_all.sh
./build_all.sh
```

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！