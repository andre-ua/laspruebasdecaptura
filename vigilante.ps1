Set-Location "C:\laspruebasdecaptura"

while ($true) {
    .\captura.ps1 -X 200 -Y 200 -Ancho 1000 -Alto 800
    Start-Sleep -Seconds 60
}
