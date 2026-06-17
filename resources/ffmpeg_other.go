//go:build !windows

package resources

func GetFFmpegPath() string {
	return "ffmpeg"
}