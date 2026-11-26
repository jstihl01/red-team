# Imprime el SHA-256 de un fichero (por ejemplo, el .zip que se va a revisar).
# Uso: pwsh -NoProfile -File hash-fichero.ps1 -Ruta <fichero>
param([Parameter(Mandatory = $true)][string]$Ruta)
$ErrorActionPreference = "Stop"
(Get-FileHash -LiteralPath $Ruta -Algorithm SHA256).Hash
