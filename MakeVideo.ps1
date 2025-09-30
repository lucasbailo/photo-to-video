# ================= CONFIGURAÇÃO =================
$ImageFolder = "D:\PastaDasImagens"
$OutputVideo = "D:\Videos\NomeDoVideo.mp4"
$MusicFile = ""
$PhotoDuration = 4.5
$TargetWidth = 1920
$TargetHeight = 1080
$FFmpegPath = "C:\ffmpeg\ffmpeg-8.0-full_build\bin\ffmpeg.exe"

# ================= OBTER IMAGENS =================
$images = Get-ChildItem -Path $ImageFolder -File |
          Where-Object { $_.Extension -match '(?i)jpg|jpeg|png' } |
          Sort-Object Name

if (-not $images -or $images.Count -eq 0) {
    Write-Error "Nenhuma imagem encontrada em $ImageFolder"
    exit
}

# ================= CRIAR PASTA TEMPORÁRIA =================
$TempDir = Join-Path $ImageFolder "temp_ffmpeg"
if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force }
New-Item -ItemType Directory -Path $TempDir

# Redimensiona e converte todas as imagens para JPEG sequencial
$i = 1
foreach ($img in $images) {
    $dest = Join-Path $TempDir ("{0:D4}.jpg" -f $i)
    & $FFmpegPath -y -i $img.FullName -vf "scale=${TargetWidth}:${TargetHeight}:force_original_aspect_ratio=decrease,pad=${TargetWidth}:${TargetHeight}:(ow-iw)/2:(oh-ih)/2" -q:v 2 $dest
    $i++
}

# ================= GERAR VÍDEO =================
$framerate = 1 / $PhotoDuration
$inputPattern = Join-Path $TempDir "%04d.jpg"

$ffmpegArgs = @(
    "-framerate", "$framerate",
    "-i", $inputPattern,
    "-c:v", "libx264",
    "-r", "30",
    "-pix_fmt", "yuv420p"
)

# Música opcional
if ($MusicFile -ne "") {
    $ffmpegArgs += "-i"; $ffmpegArgs += $MusicFile
    $ffmpegArgs += "-shortest"; $ffmpegArgs += "-c:a"; $ffmpegArgs += "aac"
}

$ffmpegArgs += $OutputVideo

Write-Host "Executando FFmpeg..."
& $FFmpegPath @ffmpegArgs
Write-Host "Vídeo gerado: $OutputVideo"
