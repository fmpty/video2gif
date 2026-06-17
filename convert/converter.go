package convert

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"video2gif/resources"
)

type ConvertOptions struct {
	InputPath   string
	OutputPath  string
	Width       int
	Height      int
	FPS         int
	Start       string
	Duration    string
	Quality     int
	PalettePath string
}

func NewConvertOptions(inputPath, outputPath string) *ConvertOptions {
	return &ConvertOptions{
		InputPath:  inputPath,
		OutputPath: outputPath,
		Width:      480,
		Height:     0,
		FPS:        10,
		Quality:    5,
	}
}

func Convert(options *ConvertOptions) error {
	if err := validateOptions(options); err != nil {
		return err
	}

	if err := ensureOutputDir(options.OutputPath); err != nil {
		return err
	}

	palettePath := options.PalettePath
	if palettePath == "" {
		palettePath = filepath.Join(os.TempDir(), "video2gif_palette.png")
		defer os.Remove(palettePath)
	}

	if err := generatePalette(options, palettePath); err != nil {
		return fmt.Errorf("生成调色板失败: %w", err)
	}

	if err := generateGIF(options, palettePath); err != nil {
		return fmt.Errorf("生成 GIF 失败: %w", err)
	}

	return nil
}

func validateOptions(options *ConvertOptions) error {
	if options.InputPath == "" {
		return fmt.Errorf("输入路径不能为空")
	}

	if options.OutputPath == "" {
		return fmt.Errorf("输出路径不能为空")
	}

	if _, err := os.Stat(options.InputPath); os.IsNotExist(err) {
		return fmt.Errorf("输入文件不存在: %s", options.InputPath)
	}

	if options.Width <= 0 {
		return fmt.Errorf("宽度必须大于 0")
	}

	if options.FPS <= 0 {
		return fmt.Errorf("帧率必须大于 0")
	}

	if options.Quality < 1 || options.Quality > 10 {
		return fmt.Errorf("质量必须在 1-10 之间")
	}

	return nil
}

func ensureOutputDir(outputPath string) error {
	dir := filepath.Dir(outputPath)
	if dir == "." || dir == "" {
		return nil
	}

	return os.MkdirAll(dir, 0755)
}

func generatePalette(options *ConvertOptions, palettePath string) error {
	args := []string{"-y"}

	if options.Start != "" {
		args = append(args, "-ss", options.Start)
	}

	if options.Duration != "" {
		args = append(args, "-t", options.Duration)
	}

	args = append(args, "-i", options.InputPath)
	args = append(args, "-vf", fmt.Sprintf("fps=%d,scale=%d:%d:flags=lanczos,palettegen", options.FPS, options.Width, options.Height))
	args = append(args, palettePath)

	return runFFmpeg(args)
}

func generateGIF(options *ConvertOptions, palettePath string) error {
	args := []string{"-y"}

	if options.Start != "" {
		args = append(args, "-ss", options.Start)
	}

	if options.Duration != "" {
		args = append(args, "-t", options.Duration)
	}

	args = append(args, "-i", options.InputPath)
	args = append(args, "-i", palettePath)

	// Map quality (1-10) to bayer_scale (0-5)
	bayerScale := (options.Quality - 1) / 2
	filterComplex := fmt.Sprintf("[0:v]fps=%d,scale=%d:%d:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=%d",
		options.FPS, options.Width, options.Height, bayerScale)
	args = append(args, "-filter_complex", filterComplex)

	args = append(args, options.OutputPath)

	return runFFmpeg(args)
}

func runFFmpeg(args []string) error {
	var stdout, stderr bytes.Buffer

	ffmpegPath := getFFmpegPath()
	cmd := exec.Command(ffmpegPath, args...)
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	if err := cmd.Run(); err != nil {
		return fmt.Errorf("ffmpeg 执行失败: %w\n标准输出: %s\n错误输出: %s", err, stdout.String(), stderr.String())
	}

	return nil
}

func getFFmpegPath() string {
	// First try embedded ffmpeg
	embeddedPath := resources.GetFFmpegPath()
	if embeddedPath != "ffmpeg" {
		return embeddedPath
	}

	// Check environment variable
	if envPath := os.Getenv("FFMPEG_PATH"); envPath != "" {
		return envPath
	}

	// Get current working directory
	cwd, err := os.Getwd()
	if err == nil {
		currentDirFFmpeg := filepath.Join(cwd, "ffmpeg.exe")
		if _, err := os.Stat(currentDirFFmpeg); err == nil {
			return currentDirFFmpeg
		}

		localFFmpeg := filepath.Join(cwd, "ffmpeg", "ffmpeg.exe")
		if _, err := os.Stat(localFFmpeg); err == nil {
			return localFFmpeg
		}
	}

	// Check user home ffmpeg
	userFFmpeg := filepath.Join(os.Getenv("USERPROFILE"), "ffmpeg", "bin", "ffmpeg.exe")
	if _, err := os.Stat(userFFmpeg); err == nil {
		return userFFmpeg
	}

	return "ffmpeg"
}

func GetVideoInfo(inputPath string) (string, error) {
	args := []string{"-i", inputPath}
	var stderr bytes.Buffer

	cmd := exec.Command(getFFmpegPath(), args...)
	cmd.Stderr = &stderr
	cmd.Run()

	return stderr.String(), nil
}

func IsFFmpegAvailable() bool {
	ffmpegPath := getFFmpegPath()
	if ffmpegPath == "ffmpeg" {
		_, err := exec.LookPath("ffmpeg")
		return err == nil
	}

	_, err := os.Stat(ffmpegPath)
	return err == nil
}

func DetectOutputFormat(inputPath, outputPath string) string {
	if strings.HasSuffix(strings.ToLower(outputPath), ".gif") {
		return "gif"
	}

	if strings.HasSuffix(strings.ToLower(outputPath), ".webp") {
		return "webp"
	}

	return "gif"
}
