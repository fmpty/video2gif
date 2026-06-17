# Verification script
$ErrorActionPreference = "Stop"

Write-Host "=== VERIFYING VIDEO-TO-GIF APP ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check video file
Write-Host "1. Checking video file:" -ForegroundColor Yellow
if (Test-Path ".vscode\Video_2026-06-16_140119.mp4") {
    $size = [math]::Round((Get-Item ".vscode\Video_2026-06-16_140119.mp4").Length / 1KB, 2)
    Write-Host "   OK - Video_2026-06-16_140119.mp4 ($size KB)" -ForegroundColor Green
} else {
    Write-Host "   FAIL - Not found" -ForegroundColor Red
}

Write-Host ""

# 2. Check video2gif.exe
Write-Host "2. Checking video2gif.exe:" -ForegroundColor Yellow
if (Test-Path "video2gif.exe") {
    $size = [math]::Round((Get-Item "video2gif.exe").Length / 1KB, 2)
    Write-Host "   OK - video2gif.exe ($size KB)" -ForegroundColor Green
} else {
    Write-Host "   FAIL - Not found" -ForegroundColor Red
}

Write-Host ""

# 3. Check ffmpeg.exe
Write-Host "3. Checking ffmpeg.exe:" -ForegroundColor Yellow
if (Test-Path "ffmpeg.exe") {
    $size = [math]::Round((Get-Item "ffmpeg.exe").Length / 1MB, 2)
    Write-Host "   OK - ffmpeg.exe ($size MB)" -ForegroundColor Green
} else {
    Write-Host "   FAIL - Not found" -ForegroundColor Red
}

Write-Host ""

# 4. Test conversion
Write-Host "4. Testing conversion:" -ForegroundColor Yellow
$testOutput = "test_verify.gif"
.\video2gif.exe -i .vscode\Video_2026-06-16_140119.mp4 -o $testOutput -w 320 -f 10 -q 5

if ($LASTEXITCODE -eq 0 -and (Test-Path $testOutput)) {
    $size = [math]::Round((Get-Item $testOutput).Length / 1KB, 2)
    Write-Host "   OK - Conversion successful ($size KB)" -ForegroundColor Green
    Remove-Item $testOutput
} else {
    Write-Host "   FAIL - Conversion failed" -ForegroundColor Red
}

Write-Host ""

# 5. Check generated GIFs
Write-Host "5. Generated GIF files:" -ForegroundColor Yellow
$gifs = Get-ChildItem -Filter "*.gif"
foreach ($gif in $gifs) {
    $size = [math]::Round($gif.Length / 1KB, 2)
    Write-Host "   OK - $($gif.Name) ($size KB)" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== VERIFICATION COMPLETE ===" -ForegroundColor Cyan