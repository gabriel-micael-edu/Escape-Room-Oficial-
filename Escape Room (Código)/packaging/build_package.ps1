# Script de Automação de Build do Pacote MSIX para Escape Room (Oficial)
param(
    [string]$Version = "1.2.2.0"
)
$ErrorActionPreference = "Stop"

Write-Host "=== INICIANDO PROCESSO DE EMPACOTAMENTO MSIX ===" -ForegroundColor Green

# 1. Definição de Caminhos
# O projeto fonte real está em Videos\Escape Room
$sourceDir = "C:\Users\gabri\Videos\Escape Room"
$msixDir = "C:\Escape Room\Programa MSIX"
$buildDir = Join-Path $msixDir "Build"
$wrapperProjDir = Join-Path $msixDir "WrapperProject"
$outputPackage = Join-Path $msixDir "EscapeRoom_Final.msix"

Write-Host "Diretório Base: $baseDir"
Write-Host "Diretório de Build: $buildDir"
Write-Host "Pacote de Saída: $outputPackage"

# 2. Preparação do Ambiente (Limpar pasta Build)
if (Test-Path $buildDir) {
    Write-Host "Limpando diretório de build existente..." -ForegroundColor Yellow
    Remove-Item -Path $buildDir -Recurse -Force
}
New-Item -Path $buildDir -ItemType Directory | Out-Null
New-Item -Path (Join-Path $buildDir "Assets") -ItemType Directory | Out-Null

# 3. Compilação do Wrapper C# (EscapeRoom_MSIX.exe)
Write-Host "Compilando o Wrapper Executável C#..." -ForegroundColor Cyan
Push-Location $wrapperProjDir
try {
    # Executa o publish do dotnet
    dotnet publish -c Release -r win-x64 --self-contained true /p:PublishSingleFile=true /p:IncludeNativeLibrariesForSelfExtract=true
} finally {
    Pop-Location
}

# Caminho do executável compilado
$publishDir = Join-Path $wrapperProjDir "bin\Release\net9.0-windows\win-x64\publish"
$compiledWrapper = Join-Path $publishDir "EscapeRoom_MSIX.exe"

if (-not (Test-Path $compiledWrapper)) {
    Write-Error "Falha na compilação do wrapper: EscapeRoom_MSIX.exe não foi gerado!"
    exit 1
}

# Copiar o wrapper para a pasta de Build
Copy-Item -Path $compiledWrapper -Destination (Join-Path $buildDir "EscapeRoom_MSIX.exe") -Force
Write-Host "Wrapper copiado com sucesso para o build." -ForegroundColor Green

# 4. Cópia de Mídias e Executável Original
Write-Host "Copiando o executável original do jogo..." -ForegroundColor Cyan
$originalExe = Join-Path $sourceDir "Escape Room (Oficial).exe"
if (-not (Test-Path $originalExe)) {
    Write-Error "Executável original não encontrado em: $originalExe"
    exit 1
}
# Copiamos de forma segura mantendo o nome
Copy-Item -Path $originalExe -Destination (Join-Path $buildDir "Escape Room (Oficial).exe") -Force

Write-Host "Copiando e processando pasta banco de dados..." -ForegroundColor Cyan
# IMPORTANT: sourceDb must be the ORIGINAL source, NOT inside the build directory
# to avoid recursive self-copy issues causing path-too-long errors
$sourceDb = Join-Path $sourceDir "banco de dados"
$destDb = Join-Path $buildDir "banco de dados"

# Verify source exists
if (-not (Test-Path $sourceDb)) {
    Write-Error "Pasta 'banco de dados' não encontrada em: $sourceDb"
    exit 1
}

# Buscar FFmpeg para compressão de vídeo
$wingetDir = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages"
$ffmpegList = Get-ChildItem -Path $wingetDir -Filter "ffmpeg.exe" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -like "*\bin\ffmpeg.exe" }
$ffmpegPath = $null
if ($ffmpegList) {
    $ffmpegPath = ($ffmpegList | Sort-Object FullName -Descending | Select-Object -First 1).FullName
    Write-Host "FFmpeg encontrado em: $ffmpegPath" -ForegroundColor Gray
}

# Use robocopy for all files - fast, reliable, handles long paths correctly
# Note: FFmpeg stderr causes NativeCommandError in PowerShell; use robocopy only
Write-Host "Copiando todos os arquivos com Robocopy..." -ForegroundColor Cyan
$robocopyResult = robocopy $sourceDb $destDb /E /R:2 /W:2 /NP /NFL /NDL
# Robocopy exit codes 0-7 are success (8+ are errors)
if ($LASTEXITCODE -ge 8) {
    Write-Error "Robocopy falhou com codigo: $LASTEXITCODE"
    exit 1
}
Write-Host "Copia concluida." -ForegroundColor Green



Write-Host "Copiando config.json padrão..." -ForegroundColor Cyan
Copy-Item -Path (Join-Path $sourceDir "config.json") -Destination (Join-Path $buildDir "config.json") -Force

Write-Host "Copiando novidades da versão PDF..." -ForegroundColor Cyan
$pdfFileMatch = Get-ChildItem -Path $sourceDir -Filter "*Novidades*.pdf" | Select-Object -First 1
if ($pdfFileMatch) {
    $destFile = Join-Path $buildDir "Novidades da Versão (Escape Room) $Version.pdf"
    Copy-Item -Path $pdfFileMatch.FullName -Destination $destFile -Force
    Write-Host "PDF de novidades copiado para: $destFile" -ForegroundColor Green
} else {
    Write-Warning "PDF de novidades (*Novidades*.pdf) não encontrado na origem: $sourceDir"
}

# 5. Geração de Assets Visuais (Placeholders PNG)
Write-Host "Gerando placeholders de imagem PNG para o manifesto..." -ForegroundColor Cyan
Add-Type -AssemblyName System.Drawing

function Create-PlaceholderImage ([int]$width, [int]$height, [string]$filename) {
    $path = Join-Path (Join-Path $buildDir "Assets") $filename
    $bmp = [System.Drawing.Bitmap]::new($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bmp)
    
    # Preencher com uma cor roxa escura (visual moderno/Premium)
    $color = [System.Drawing.Color]::FromArgb(45, 27, 85)
    $graphics.Clear($color)
    
    # Desenhar um retângulo/borda interna sutil
    $penColor = [System.Drawing.Color]::FromArgb(120, 80, 220)
    $pen = [System.Drawing.Pen]::new($penColor, [float]4)
    $graphics.DrawRectangle($pen, 2, 2, ($width - 5), ($height - 5))
    
    # Desenhar uma marca sutil "ER" no centro para parecer premium
    $minDim = [Math]::Min($width, $height)
    $fontSize = [Math]::Max([float]8, [float]($minDim / 4))
    $font = [System.Drawing.Font]::new("Segoe UI", [float]$fontSize, [System.Drawing.FontStyle]::Bold)
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    
    $text = "ER"
    $textSize = $graphics.MeasureString($text, $font)
    $posX = ($width - $textSize.Width) / 2
    $posY = ($height - $textSize.Height) / 2
    
    $graphics.DrawString($text, $font, $brush, $posX, $posY)
    
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bmp.Dispose()
    Write-Host "Gerado asset: $filename (${width}x${height})" -ForegroundColor Gray
}

Create-PlaceholderImage 150 150 "Square150x150Logo.png"
Create-PlaceholderImage 44 44 "Square44x44Logo.png"
Create-PlaceholderImage 50 50 "StoreLogo.png"
Create-PlaceholderImage 310 150 "Wide310x150Logo.png"
Create-PlaceholderImage 71 71 "Square71x71Logo.png"
Create-PlaceholderImage 310 310 "Square310x310Logo.png"
Create-PlaceholderImage 44 44 "BadgeLogo.png"

# 6. Geração do Manifesto AppxManifest.xml
Write-Host "Criando o manifesto AppxManifest.xml..." -ForegroundColor Cyan
$publisherDisplayName = "L" + [char]0xED + "bera EdTech"
$manifestContent = @"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
         xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
         xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities"
         IgnorableNamespaces="uap rescap">

  <Identity Name="LberaEdTech.EscapeRoomOficial"
            Publisher="CN=BA3135D3-F0A9-44A4-98BC-E5E74AC284C8"
            Version="$Version"
            ProcessorArchitecture="x64" />

  <Properties>
    <DisplayName>Escape Room (Oficial)</DisplayName>
    <PublisherDisplayName>$publisherDisplayName</PublisherDisplayName>
    <Logo>Assets\StoreLogo.png</Logo>
  </Properties>

  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.17763.0" MaxVersionTested="10.0.22000.0" />
  </Dependencies>

  <Resources>
    <Resource Language="pt-BR" />
  </Resources>

  <Applications>
    <Application Id="App"
                 Executable="EscapeRoom_MSIX.exe"
                 EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="Escape Room (Oficial)"
                          Description="Escape Room (Oficial)"
                          BackgroundColor="#2D1B55"
                          Square150x150Logo="Assets\Square150x150Logo.png"
                          Square44x44Logo="Assets\Square44x44Logo.png">
        <uap:DefaultTile Wide310x150Logo="Assets\Wide310x150Logo.png"
                         Square71x71Logo="Assets\Square71x71Logo.png"
                         Square310x310Logo="Assets\Square310x310Logo.png">
          <uap:ShowNameOnTiles>
            <uap:ShowOn Tile="square150x150Logo" />
            <uap:ShowOn Tile="wide310x150Logo" />
            <uap:ShowOn Tile="square310x310Logo" />
          </uap:ShowNameOnTiles>
        </uap:DefaultTile>
        <uap:SplashScreen Image="Assets\Square150x150Logo.png" />
      </uap:VisualElements>
    </Application>
  </Applications>

  <Capabilities>
    <rescap:Capability Name="runFullTrust" />
  </Capabilities>
</Package>
"@

$manifestPath = Join-Path $buildDir "AppxManifest.xml"
[System.IO.File]::WriteAllText($manifestPath, $manifestContent, [System.Text.Encoding]::UTF8)

# 7. Empacotamento usando o MakeAppx
Write-Host "Buscando o makeappx.exe..." -ForegroundColor Cyan
$nugetDir = "$env:USERPROFILE\.nuget\packages\microsoft.windows.sdk.buildtools"
$makeAppxList = Get-ChildItem -Path $nugetDir -Filter "makeappx.exe" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -like "*\x64\makeappx.exe" }

if (-not $makeAppxList) {
    Write-Error "Não foi possível encontrar o makeappx.exe no diretório NuGet!"
    exit 1
}

# Escolhe a versão mais recente
$makeAppxPath = ($makeAppxList | Sort-Object FullName -Descending | Select-Object -First 1).FullName
Write-Host "Usando MakeAppx em: $makeAppxPath" -ForegroundColor Gray

# Remover pacote final anterior se existir
if (Test-Path $outputPackage) {
    Remove-Item -Path $outputPackage -Force
}

Write-Host "Executando o MakeAppx pack..." -ForegroundColor Cyan
# Chama o MakeAppx
& $makeAppxPath pack /d $buildDir /p $outputPackage /o

Write-Host "=== EMPACOTAMENTO CONCLUÍDO COM SUCESSO! ===" -ForegroundColor Green
Write-Host "Pacote final gerado em: $outputPackage" -ForegroundColor Green
