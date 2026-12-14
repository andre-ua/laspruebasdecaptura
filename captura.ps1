
param(
    [int]$X = 200,
    [int]$Y = 200,
    [int]$Ancho = 1000,
    [int]$Alto = 800
)

$ErrorActionPreference = "Stop"

# Configuración del repositorio
$repo = "C:\laspruebasdecaptura"
$carpeta = Join-Path $repo "imagenes"

try {
    # Comprobar repositorio
    if (-not (Test-Path $repo)) {
        throw "No existe el repositorio: $repo"
    }

    Set-Location $repo

    # Configurar DPI
    Add-Type -AssemblyName System.Drawing

    # Crear carpeta de imágenes
    New-Item -ItemType Directory -Force -Path $carpeta |
        Out-Null

    # Nombre del archivo
    $nombre = "captura_{0}.png" -f (
        Get-Date -Format "yyyyMMdd_HHmmss"
    )

    $rutaRepo = Join-Path $carpeta $nombre

    # Capturar pantalla
    $bmp = New-Object System.Drawing.Bitmap(
        $Ancho, $Alto
    )

    try {
        $g = [System.Drawing.Graphics]::FromImage($bmp)

        try {
            $g.CopyFromScreen(
                $X, $Y, 0, 0, $bmp.Size
            )

            $bmp.Save(
                $rutaRepo,
                [System.Drawing.Imaging.ImageFormat]::Png
            )
        }
        finally {
            $g.Dispose()
        }
    }
    finally {
        $bmp.Dispose()
    }

    # Comprobar archivo
    if (-not (Test-Path $rutaRepo)) {
        throw "No se pudo guardar la imagen."
    }

    Write-Host "Captura guardada: $rutaRepo"

    # Actualizar repositorio
    git pull --rebase origin main

    if ($LASTEXITCODE -ne 0) {
        throw "Error al actualizar Git."
    }

    # Agregar imagen
    git add "imagenes/$nombre"

    if ($LASTEXITCODE -ne 0) {
        throw "Error al agregar la imagen."
    }

    # Crear commit
    git commit -m "Captura $nombre"

    if ($LASTEXITCODE -ne 0) {
        throw "Error al crear el commit."
    }

    # Subir a GitHub
    git push origin main

    if ($LASTEXITCODE -ne 0) {
        throw "Error al subir la imagen."
    }

    $url = "https://raw.githubusercontent.com/andre-ua/laspruebasdecaptura/main/imagenes/$nombre"

    Write-Host "Captura subida correctamente."
    Write-Host "URL: $url"
}
catch {
    Write-Error $_
    exit 1
}

