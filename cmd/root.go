package cmd

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"video2gif/convert"

	"github.com/spf13/cobra"
)

var (
	outputPath  string
	width       int
	height      int
	fps         int
	start       string
	duration    string
	quality     int
	palettePath string
)

var validExtensions = []string{".mp4", ".avi", ".mov", ".flv", ".mkv", ".webm", ".wmv", ".mpeg", ".mpg"}

func isValidVideoFile(path string) bool {
	ext := strings.ToLower(filepath.Ext(path))
	for _, validExt := range validExtensions {
		if ext == validExt {
			return true
		}
	}
	return false
}

var rootCmd = &cobra.Command{
	Use:   "video2gif",
	Short: "跨平台视频转 GIF 工具",
	Long:  `video2gif 是一个基于 Go 和 ffmpeg 的跨平台视频转 GIF 工具。支持拖放视频文件直接转换。`,
	Run: func(cmd *cobra.Command, args []string) {
		inputPath := ""

		if len(args) > 0 && isValidVideoFile(args[0]) {
			inputPath = args[0]
		}

		if inputPath == "" {
			fmt.Println("用法: video2gif [输入视频文件] 或直接拖放视频文件到 exe 上")
			fmt.Println("")
			fmt.Println("选项:")
			fmt.Println("  -o, --output    输出 GIF 文件路径")
			fmt.Println("  -w, --width     输出宽度 (默认 480)")
			fmt.Println("  -H, --height    输出高度 (0 自动)")
			fmt.Println("  -f, --fps       帧率 (默认 10)")
			fmt.Println("  -q, --quality   质量 1-10 (默认 5)")
			fmt.Println("  -s, --start     开始时间 (如 00:00:10)")
			fmt.Println("  -d, --duration  持续时间 (秒)")
			fmt.Println("")
			fmt.Println("支持的视频格式: mp4, avi, mov, flv, mkv, webm, wmv, mpeg")
			os.Exit(1)
		}

		if _, err := os.Stat(inputPath); os.IsNotExist(err) {
			fmt.Printf("错误: 文件不存在: %s\n", inputPath)
			os.Exit(1)
		}

		if outputPath == "" {
			ext := filepath.Ext(inputPath)
			outputPath = strings.TrimSuffix(inputPath, ext) + ".gif"
		}

		options := convert.NewConvertOptions(inputPath, outputPath)
		if width > 0 {
			options.Width = width
		}
		if height > 0 {
			options.Height = height
		}
		if fps > 0 {
			options.FPS = fps
		}
		if quality > 0 {
			options.Quality = quality
		}
		if start != "" {
			options.Start = start
		}
		if duration != "" {
			options.Duration = duration
		}
		if palettePath != "" {
			options.PalettePath = palettePath
		}

		fmt.Printf("开始转换: %s\n", filepath.Base(inputPath))
		fmt.Printf("输出路径: %s\n", outputPath)
		fmt.Printf("参数: 宽度=%d, 高度=%d, 帧率=%d, 质量=%d\n", options.Width, options.Height, options.FPS, options.Quality)

		if err := convert.Convert(options); err != nil {
			fmt.Printf("转换失败: %v\n", err)
			os.Exit(1)
		}

		fmt.Printf("\n转换成功! 输出文件: %s\n", outputPath)
	},
}

func Execute() {
	if err := rootCmd.Execute(); err != nil {
		fmt.Println(err)
		os.Exit(1)
	}
}

func init() {
	rootCmd.Flags().StringVarP(&outputPath, "output", "o", "", "输出 GIF 文件路径")
	rootCmd.Flags().IntVarP(&width, "width", "w", 480, "输出 GIF 宽度")
	rootCmd.Flags().IntVarP(&height, "height", "H", 0, "输出 GIF 高度 (0 表示自动)")
	rootCmd.Flags().IntVarP(&fps, "fps", "f", 10, "输出 GIF 帧率")
	rootCmd.Flags().StringVarP(&start, "start", "s", "", "开始时间 (如: 00:00:10)")
	rootCmd.Flags().StringVarP(&duration, "duration", "d", "", "持续时间 (如: 5)")
	rootCmd.Flags().IntVarP(&quality, "quality", "q", 5, "输出质量 (1-10)")
	rootCmd.Flags().StringVarP(&palettePath, "palette", "p", "", "自定义调色板路径")
}