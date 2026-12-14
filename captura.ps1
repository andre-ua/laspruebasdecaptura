param(
    [int]$X = 100,
    [int]$Y = 100,
    [int]$Ancho = 800,
    [int]$Alto = 600
)

Add-Type -TypeDefinition "@
using System.Runtime.InteropServices;
public class Dpi { [DllImport(\"user32.dll\")] public static extern bool SetProcessDPIAware(); }
"@
[Dpi]::SetProcessDPIAware() | Out-Null
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

$repo = "C:\laspruebasdecaptura"
Set-Location $repo

[System.Windows.Forms.MessageBox]::Show(
    "Se va a tomar una captura de pantalla y subirla al repositorio.",
    "Captura en curso",
    [System.Windows.Forms.MessageBoxButtons]::OK,
    [System.Windows.Forms.MessageBoxIcon]::Information
) | Out-Null

Start-Sleep -Seconds 2

$nombre = "captura_{0}.png" -f (Get-Date -Format "yyyyMMdd_HHmmss")
$rutaTemp = Join-Path $env:TEMP $nombre

$bmp = New-Object System.Drawing.Bitmap $Ancho, $Alto
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($X, $Y, 0, 0, $bmp.Size)
$bmp.Save($rutaTemp, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

$carpeta = Join-Path $repo "imagenes"
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
$rutaRepo = Join-Path $carpeta $nombre
Move-Item $rutaTemp $rutaRepo -Force

git pull --rebase origin main
git add "imagenes/$nombre"
git commit -m "Captura $nombre" | Out-Null
git push origin main

if (Test-Path $rutaRepo) {
    Remove-Item $rutaRepo -Force
    git add -A
    git commit -m "Limpieza local $nombre" | Out-Null
    git push origin main
}

$url = "https://raw.githubusercontent.com/andre-ua/laspruebasdecaptura/main/imagenes/$nombre"
Write-Output "Captura enviada y borrada localmente: $url"
