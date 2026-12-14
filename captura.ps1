param(
    [int]$X = 200,
    [int]$Y = 200,
    [int]$Ancho = 1000,
    [int]$Alto = 800
)

Add-Type -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();' -Name Dpi -Namespace Win32
[Win32.Dpi]::SetProcessDPIAware() | Out-Null
Add-Type -AssemblyName System.Drawing

$repo = "C:\laspruebasdecaptura"
Set-Location $repo

Start-Sleep -Seconds 2

$nombre = "captura_{0}.png" -f (Get-Date -Format "yyyyMMdd_HHmmss")
$carpeta = Join-Path $repo "imagenes"
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
$rutaRepo = Join-Path $carpeta $nombre

$bmp = New-Object System.Drawing.Bitmap $Ancho, $Alto
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($X, $Y, 0, 0, $bmp.Size)
$bmp.Save($rutaRepo, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

git pull --rebase origin main
git add "imagenes/$nombre"
git commit -m "Captura $nombre" | Out-Null
git push origin main

$url = "https://raw.githubusercontent.com/andre-ua/laspruebasdecaptura/main/imagenes/$nombre"
Write-Output "Captura enviada: $url"
