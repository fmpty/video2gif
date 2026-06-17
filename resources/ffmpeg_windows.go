//go:build windows

package resources

import (
	"embed"
	"fmt"
	"os"
	"path/filepath"
)

//go:embed ffmpeg.exe
var ffmpegFS embed.FS

func ExtractFFmpeg() (string, error) {
	data, err := ffmpegFS.ReadFile("ffmpeg.exe")
	if err != nil {
		return "", fmt.Errorf("failed to read embedded ffmpeg: %w", err)
	}

	tempDir := os.TempDir()
	ffmpegPath := filepath.Join(tempDir, "video2gif_ffmpeg.exe")

	if err := os.WriteFile(ffmpegPath, data, 0755); err != nil {
		return "", fmt.Errorf("failed to write ffmpeg to temp: %w", err)
	}

	return ffmpegPath, nil
}

func GetFFmpegPath() string {
	path, err := ExtractFFmpeg()
	if err != nil {
		return "ffmpeg"
	}
	return path
}