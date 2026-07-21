# XOXO Build Script - Downloads SDL2 deps and compiles with MSVC
$ErrorActionPreference = "Stop"

$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$DepsDir    = Join-Path $ProjectDir "deps"
$OutDir     = Join-Path $ProjectDir "bin"

# SDL2 release URLs (VC/MSVC versions)
$SDL2_URL     = "https://github.com/libsdl-org/SDL/releases/download/release-2.30.9/SDL2-devel-2.30.9-VC.zip"
$SDL2_IMG_URL = "https://github.com/libsdl-org/SDL_image/releases/download/release-2.8.2/SDL2_image-devel-2.8.2-VC.zip"
$SDL2_TTF_URL = "https://github.com/libsdl-org/SDL_ttf/releases/download/release-2.22.0/SDL2_ttf-devel-2.22.0-VC.zip"

$SDL2_ZIP     = Join-Path $DepsDir "SDL2.zip"
$SDL2_IMG_ZIP = Join-Path $DepsDir "SDL2_image.zip"
$SDL2_TTF_ZIP = Join-Path $DepsDir "SDL2_ttf.zip"

New-Item -ItemType Directory -Force -Path $DepsDir | Out-Null
New-Item -ItemType Directory -Force -Path $OutDir  | Out-Null

function Download-If-Missing($url, $dest) {
    if (-not (Test-Path $dest)) {
        Write-Host "Downloading $([System.IO.Path]::GetFileName($dest))..."
        Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
    } else {
        Write-Host "Already downloaded: $([System.IO.Path]::GetFileName($dest))"
    }
}

# --- Download ---
Download-If-Missing $SDL2_URL     $SDL2_ZIP
Download-If-Missing $SDL2_IMG_URL $SDL2_IMG_ZIP
Download-If-Missing $SDL2_TTF_URL $SDL2_TTF_ZIP

# --- Extract ---
function Extract-If-Missing($zip, $destDir) {
    if (-not (Test-Path $destDir)) {
        Write-Host "Extracting $([System.IO.Path]::GetFileName($zip))..."
        Expand-Archive -Path $zip -DestinationPath $DepsDir -Force
    } else {
        Write-Host "Already extracted: $([System.IO.Path]::GetFileName($zip))"
    }
}

Extract-If-Missing $SDL2_ZIP     (Join-Path $DepsDir "SDL2-2.30.9")
Extract-If-Missing $SDL2_IMG_ZIP (Join-Path $DepsDir "SDL2_image-2.8.2")
Extract-If-Missing $SDL2_TTF_ZIP (Join-Path $DepsDir "SDL2_ttf-2.22.0")

# --- Paths ---
$SDL2_DIR     = Join-Path $DepsDir "SDL2-2.30.9"
$SDL2_IMG_DIR = Join-Path $DepsDir "SDL2_image-2.8.2"
$SDL2_TTF_DIR = Join-Path $DepsDir "SDL2_ttf-2.22.0"

$IncludeDirs = @(
    (Join-Path $SDL2_DIR     "include"),
    (Join-Path $SDL2_IMG_DIR "include"),
    (Join-Path $SDL2_TTF_DIR "include")
)

$LibDirs = @(
    (Join-Path $SDL2_DIR     "lib\x64"),
    (Join-Path $SDL2_IMG_DIR "lib\x64"),
    (Join-Path $SDL2_TTF_DIR "lib\x64")
)

$Libs = "SDL2.lib", "SDL2main.lib", "SDL2_image.lib", "SDL2_ttf.lib", "shell32.lib"

# --- Copy DLLs ---
Write-Host "Copying DLLs to bin..."
$DllDirs = $LibDirs
foreach ($dir in $DllDirs) {
    Get-ChildItem $dir -Filter "*.dll" -ErrorAction SilentlyContinue | Copy-Item -Destination $OutDir -Force
}

# Copy font and images to bin
if (Test-Path (Join-Path $ProjectDir "font")) {
    Copy-Item -Path (Join-Path $ProjectDir "font")   -Destination (Join-Path $OutDir "font")   -Recurse -Force
}
if (Test-Path (Join-Path $ProjectDir "images")) {
    Copy-Item -Path (Join-Path $ProjectDir "images") -Destination (Join-Path $OutDir "images") -Recurse -Force
}

# --- Find MSVC cl.exe ---
$ClExe = Get-ChildItem "C:\Program Files\Microsoft Visual Studio" -Recurse -Filter "cl.exe" -ErrorAction SilentlyContinue |
         Where-Object { $_.FullName -like "*Hostx64\x64*" } |
         Select-Object -First 1 -ExpandProperty FullName

if (-not $ClExe) {
    Write-Error "Could not find MSVC cl.exe. Make sure Visual Studio is installed."
    exit 1
}

Write-Host "Using compiler: $ClExe"

# Find vcvars64.bat directly
$VcVars = Get-ChildItem "C:\Program Files\Microsoft Visual Studio" -Recurse -Filter "vcvars64.bat" -ErrorAction SilentlyContinue |
          Select-Object -First 1 -ExpandProperty FullName

# --- Build compile command ---
$IncFlags = ($IncludeDirs | ForEach-Object { "/I`"$_`"" }) -join " "
$LibFlags = ($LibDirs     | ForEach-Object { "/LIBPATH:`"$_`"" }) -join " "
$LibNames = ($Libs        | ForEach-Object { "$_" }) -join " "

$Sources = "`"$ProjectDir\main.c`" `"$ProjectDir\XOXO_Button.c`""
$OutExe  = Join-Path $OutDir "XOXO.exe"

$CompileCmd = "cl.exe /W3 /O2 /TC $IncFlags $Sources /Fe:`"$OutExe`" /link $LibFlags $LibNames /SUBSYSTEM:CONSOLE"

# Run via vcvars bat so MSVC env is set up
$BatchContent = @"
@echo off
call "$VcVars"
$CompileCmd
"@

$BatchFile = Join-Path $env:TEMP "xoxo_build.bat"
Set-Content -Path $BatchFile -Value $BatchContent -Encoding ASCII

Write-Host "`nCompiling..."
cmd /c $BatchFile

if ($LASTEXITCODE -ne 0) {
    Write-Error "Compilation failed!"
    exit 1
}

Write-Host "`nBuild successful! Running XOXO.exe..."
Start-Process -FilePath $OutExe -WorkingDirectory $OutDir
