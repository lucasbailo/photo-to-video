
# 📄 PowerShell Script Documentation – Video from Photos

## 1. Overview

This PowerShell script creates a video from a folder containing images (`.jpg`, `.jpeg`, `.png`).  

Features:

- Resizes all images to a standard resolution (1920x1080) while maintaining aspect ratio.  
- Centers images and adds padding if necessary.  
- Converts all images to high-quality JPEG.  
- Generates a continuous video with all images.  
- Optionally adds background music.  
- Compatible with FFmpeg version 8.0-full_build (Windows).  

---

## 2. Requirements

- **PowerShell** (Windows 10 or later recommended)  
- **FFmpeg 8.0-full_build** (download from [https://www.gyan.dev/ffmpeg/builds/](https://www.gyan.dev/ffmpeg/builds/))  
  - Folder structure after extraction:

```
C:\fmpe\fmpeg-8.0-full_build\bin
  ffmpeg.exe
  ffplay.exe
  ffprobe.exe
```

- Folder containing images (preferably `.jpg`, `.jpeg`, or `.png`)  

---

## 3. Script Configuration

```powershell
$ImageFolder   = "D:YourImages"                   # Folder containing images
$OutputVideo   = "D:\Videos\YourVideo.mp4"  # Output video file path
$MusicFile     = ""                                 # Background music (optional)
$PhotoDuration = 1.5                                # Duration of each photo in seconds
$FadeDuration  = 0.5                                # Duration of fade transitions
$TargetWidth   = 1920                               # Video width
$TargetHeight  = 1080                               # Video height
$FFmpegPath    = "C:\fmpeg\fmpeg-8.0-full_build\bin\fmpeg.exe"  # Path to FFmpeg
```

- `$PhotoDuration`: controls how long each image appears in the video.  
- `$FadeDuration`: controls the duration of smooth transitions (fade) between images.  
- `$MusicFile`: leave as `""` if no music is desired.  

---

## 4. Script Workflow

### 4.1. Get images

```powershell
$images = Get-ChildItem -Path $ImageFolder -File |
          Where-Object { $_.Extension -match '(?i)jpg|jpeg|png' } |
          Sort-Object Name
```

- Lists all files with `.jpg`, `.jpeg`, or `.png` extensions.  
- `(?i)` → case-insensitive.  
- `Sort-Object Name` → ensures images are processed in alphabetical order.  

Check if any images are found:

```powershell
if (-not $images -or $images.Count -eq 0) {
    Write-Error "No images found in $ImageFolder"
    exit
}
```

---

### 4.2. Create temporary folder

```powershell
$TempDir = Join-Path $ImageFolder "temp_ffmpeg"
if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force }
New-Item -ItemType Directory -Path $TempDir
```

- Creates a temporary folder to store resized and sequentially numbered images.  
- Removes any existing folder to avoid conflicts.

---

### 4.3. Resize and convert images

```powershell
$i = 1
foreach ($img in $images) {
    $dest = Join-Path $TempDir ("{0:D4}.jpg" -f $i)
    & $FFmpegPath -y -i $img.FullName -vf "scale=${TargetWidth}:${TargetHeight}:force_original_aspect_ratio=decrease,pad=${TargetWidth}:${TargetHeight}:(ow-iw)/2:(oh-ih)/2" -q:v 2 $dest
    $i++
}
```

- Resizes each image to 1920x1080 while maintaining aspect ratio.  
- Centers the image and adds black padding if needed.  
- Converts all images to **high-quality JPEG** (`-q:v 2`).  
- Sequentially numbers images: `0001.jpg`, `0002.jpg`, … compatible with FFmpeg.  

---

### 4.4. Generate final video

```powershell
$framerate = 1 / $PhotoDuration
$inputPattern = Join-Path $TempDir "%04d.jpg"

$ffmpegArgs = @(
    "-framerate", "$framerate",
    "-i", $inputPattern,
    "-c:v", "libx264",
    "-r", "30",
    "-pix_fmt", "yuv420p"
)
```

- `-framerate`: controls how long each photo appears.  
- `-c:v libx264`: H.264 codec for wide compatibility.  
- `-r 30`: output frame rate (30 fps).  
- `-pix_fmt yuv420p`: format compatible with most players.

---

### 4.5. Add music (optional)

```powershell
if ($MusicFile -ne "") {
    $ffmpegArgs += "-i"; $ffmpegArgs += $MusicFile
    $ffmpegArgs += "-shortest"; $ffmpegArgs += "-c:a"; $ffmpegArgs += "aac"
}
```

- `-shortest`: video ends when music or image sequence ends.  
- `-c:a aac`: audio codec compatible with MP4.

---

### 4.6. Run FFmpeg

```powershell
$ffmpegArgs += $OutputVideo
& $FFmpegPath @ffmpegArgs
Write-Host "Video generated: $OutputVideo"
```

- Executes FFmpeg with all parameters.  
- Generates final output video at `$OutputVideo`.

---

## 5. Notes

- **FFmpeg compatibility**: tested with version **8.0-full_build (Windows)**.  
- **Different image dimensions**: automatic resizing prevents black screens and keeps aspect ratio.  
- **Fade/Transition**: not applied individually for large number of images to prevent black frames.  
- **Pixel format warnings** (`deprecated pixel format`) may appear but do not affect output quality.

---

## 6. How to Run

1. Open PowerShell.  
2. Navigate to the script folder:

```powershell
cd C:\Scripts
```

3. Temporarily allow script execution:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

4. Run the script:

```powershell
.\MakeVideo.ps1
```

- All images in the folder will be processed.  
- Output video will be generated at `$OutputVideo`.  
- Music will be added if `$MusicFile` is defined.
