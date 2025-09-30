
# 📄 Documentação do Script PowerShell – Vídeo a partir de Fotos

## 1. Descrição Geral

Este script PowerShell permite criar um vídeo a partir de uma pasta com imagens (`.jpg`, `.jpeg`, `.png`).  

Funcionalidades:

- Redimensiona todas as imagens para uma resolução padrão (1920x1080) mantendo a proporção.  
- Centraliza e adiciona padding se necessário.  
- Converte todas as imagens para JPG de alta qualidade.  
- Gera vídeo contínuo com todas as imagens.  
- Permite adicionar música de fundo opcional.  
- Compatível com FFmpeg versão 8.0-full_build (Windows).  

---

## 2. Requisitos

- **PowerShell** (Windows 10 ou superior recomendado)  
- **FFmpeg 8.0-full_build** (baixado de [https://www.gyan.dev/ffmpeg/builds/](https://www.gyan.dev/ffmpeg/builds/))  
  - Estrutura da pasta após extração:

```
C:\fmpeg\fmpeg-8.0-full_build\bin
  ffmpeg.exe
  ffplay.exe
  ffprobe.exe
```

- Pasta com imagens (preferencialmente `.jpg`, `.jpeg` ou `.png`)  

---

## 3. Configurações do Script

```powershell
$ImageFolder   = "D:\PastaDasImagens"                   # Pasta onde estão as imagens
$OutputVideo   = "D:\Videos\NomeDoVideo.mp4"  # Caminho do arquivo de vídeo final
$MusicFile     = ""                                 # Música de fundo (opcional)
$PhotoDuration = 1.5                                # Duração de cada foto no vídeo(segundos)
$FadeDuration  = 0.5                                # Duração do fade (segundos)
$TargetWidth   = 1920                               # Largura do vídeo final
$TargetHeight  = 1080                               # Altura do vídeo final
$FFmpegPath    = "C:\ffmpeg\ffmpeg-8.0-full_build\bin"  # Caminho do FFmpeg
```

- `$PhotoDuration`: controla quanto tempo cada imagem ficará visível no vídeo.  
- `$FadeDuration`: controla a duração de transições suaves (fade) entre imagens.  
- `$MusicFile`: se não quiser música, deixar vazio `""`.  

---

## 4. Fluxo do Script

### 4.1. Obter imagens

```powershell
$images = Get-ChildItem -Path $ImageFolder -File |
          Where-Object { $_.Extension -match '(?i)jpg|jpeg|png' } |
          Sort-Object Name
```

- Lista todos os arquivos na pasta com extensão `.jpg`, `.jpeg` ou `.png`.  
- `(?i)` → ignora maiúsculas/minúsculas.  
- `Sort-Object Name` → garante que a ordem das imagens siga a ordem alfabética.  

Verificação se encontrou imagens:

```powershell
if (-not $images -or $images.Count -eq 0) {
    Write-Error "Nenhuma imagem encontrada em $ImageFolder"
    exit
}
```

---

### 4.2. Criar pasta temporária

```powershell
$TempDir = Join-Path $ImageFolder "temp_ffmpeg"
if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force }
New-Item -ItemType Directory -Path $TempDir
```

- Cria uma pasta temporária para armazenar imagens redimensionadas e numeradas.  
- Remove qualquer pasta antiga para evitar conflitos.

---

### 4.3. Redimensionar e converter imagens

```powershell
$i = 1
foreach ($img in $images) {
    $dest = Join-Path $TempDir ("{0:D4}.jpg" -f $i)
    & $FFmpegPath -y -i $img.FullName -vf "scale=${TargetWidth}:${TargetHeight}:force_original_aspect_ratio=decrease,pad=${TargetWidth}:${TargetHeight}:(ow-iw)/2:(oh-ih)/2" -q:v 2 $dest
    $i++
}
```

- Redimensiona cada imagem para 1920x1080 mantendo a proporção.  
- Centraliza a imagem e adiciona padding preto se necessário.  
- Converte todas as imagens para **JPEG de alta qualidade** (`-q:v 2`).  
- Numera sequencialmente: `0001.jpg`, `0002.jpg`, … para sequência compatível com FFmpeg.

---

### 4.4. Criar o vídeo final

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

- `-framerate`: controla duração de cada foto no vídeo.  
- `-c:v libx264`: codec H.264 para compatibilidade ampla.  
- `-r 30`: taxa de quadros final (30 fps).  
- `-pix_fmt yuv420p`: formato compatível com a maioria dos players.

---

### 4.5. Adicionar música (opcional)

```powershell
if ($MusicFile -ne "") {
    $ffmpegArgs += "-i"; $ffmpegArgs += $MusicFile
    $ffmpegArgs += "-shortest"; $ffmpegArgs += "-c:a"; $ffmpegArgs += "aac"
}
```

- `-shortest`: garante que o vídeo termina quando a música termina (ou a sequência de imagens).  
- `-c:a aac`: codec de áudio compatível com MP4.

---

### 4.6. Executar FFmpeg

```powershell
$ffmpegArgs += $OutputVideo
& $FFmpegPath @ffmpegArgs
Write-Host "Vídeo gerado: $OutputVideo"
```

- Executa FFmpeg com todos os parâmetros.  
- Gera o arquivo final no caminho definido por `$OutputVideo`.

---

## 5. Observações

- **Compatibilidade de FFmpeg**: versão usada é **8.0-full_build (Windows)**.  
- **Imagens com dimensões diferentes**: redimensionamento automático evita telas pretas e mantém a proporção.  
- **Fade/Transição**: para grandes quantidades de fotos (1000+), fade individual não é aplicado para evitar tela preta.  
- **Avisos de pixel format** (`deprecated pixel format`) podem aparecer, mas não afetam a qualidade ou visualização do vídeo.  

---

## 6. Como executar

1. Abra PowerShell.  
2. Navegue até a pasta do script:

```powershell
cd C:\Scripts
```

3. Libere execução temporária:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

4. Execute o script:

```powershell
.\MakeVideo.ps1
```

- Todas as imagens na pasta serão processadas.  
- O vídeo final será gerado em `$OutputVideo`.  
- Música será adicionada se `$MusicFile` estiver definido.
