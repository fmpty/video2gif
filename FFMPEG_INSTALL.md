# FFmpeg 安装指南

## 方法 1: 自动安装脚本 (推荐)

运行自动安装脚本:

```powershell
.\install_ffmpeg.bat
```

脚本会自动:
- 下载最新版本的 FFmpeg
- 安装到 `%USERPROFILE%\ffmpeg`
- 提供添加到 PATH 的选项

## 方法 2: 手动下载

1. 访问 FFmpeg 官网下载页面:
   https://ffmpeg.org/download.html#build-windows

2. 或者直接下载预编译版本:
   https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip

3. 解压到任意目录，例如: `C:\ffmpeg`

4. 将 `bin` 目录添加到系统 PATH:
   - 右键"此电脑" → 属性
   - 高级系统设置 → 环境变量
   - 在系统变量中找到 Path，点击编辑
   - 添加新条目: `C:\ffmpeg\bin`

5. 重启命令行窗口

## 方法 3: 使用包管理器

### Chocolatey
```powershell
choco install ffmpeg
```

### Scoop
```powershell
scoop install ffmpeg
```

## 验证安装

安装完成后，在新的命令行窗口中运行:

```powershell
ffmpeg -version
```

如果显示版本信息，说明安装成功。

## 临时使用 (不安装)

如果不想安装，可以修改代码直接使用 FFmpeg 的路径:

1. 下载 FFmpeg 并解压到项目目录，例如 `.\tools\ffmpeg`
2. 修改 `convert/converter.go` 中的 `runFFmpeg` 函数，指定完整路径

## 常见问题

### Q: 安装后仍然提示未找到 ffmpeg?
A: 请重启命令行窗口，确保 PATH 环境变量生效。

### Q: 下载速度慢?
A: 可以手动从国内镜像下载，或者使用代理。

### Q: 权限问题?
A: 添加到系统 PATH 需要管理员权限，请以管理员身份运行脚本。