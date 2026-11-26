# Compara dos versiones de un artefacto (dos ficheros o dos carpetas) por contenido (SHA-256)
# y escribe el resultado en Markdown. Compatible con Windows PowerShell 5.1 y PowerShell 7.
# El fichero es ASCII a proposito: PowerShell 5.1 lee los scripts sin BOM como ANSI.
#
# Uso:
#   pwsh -NoProfile -File comparar-versiones.ps1 `
#     -Anterior <ruta revisada> -Nueva <ruta nueva> -Salida <00-diferencias.md> [-Excluir ".git,node_modules,informes-red-team"]
#
# Codigos de salida: 0 = hay diferencias, 3 = las dos versiones son identicas, 1 = error.

param(
    [Parameter(Mandatory = $true)][string]$Anterior,
    [Parameter(Mandatory = $true)][string]$Nueva,
    [Parameter(Mandatory = $true)][string]$Salida,
    [string]$Excluir = ".git,node_modules,informes-red-team"
)
$ErrorActionPreference = "Stop"

try {
    $versionAnterior = Get-Item -LiteralPath $Anterior -Force
    $versionNueva = Get-Item -LiteralPath $Nueva -Force
    if ($versionAnterior.PSIsContainer -ne $versionNueva.PSIsContainer) {
        throw "Las dos versiones deben ser del mismo tipo: fichero o carpeta."
    }
    $excl = @($Excluir -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })

    function Mapa($version, [string]$nombreFichero) {
        $h = @{}
        if (-not $version.PSIsContainer) {
            $h[$nombreFichero] = [pscustomobject]@{
                Hash  = (Get-FileHash -LiteralPath $version.FullName -Algorithm SHA256).Hash
                Bytes = $version.Length
            }
            return $h
        }
        $raiz = $version.FullName.TrimEnd('\', '/')
        foreach ($f in Get-ChildItem -LiteralPath $version.FullName -Recurse -File -Force) {
            $rel = $f.FullName.Substring($raiz.Length + 1)
            $partes = $rel -split '[\\/]'
            if (@($partes | Where-Object { $excl -contains $_ }).Count -gt 0) { continue }
            $h[$rel] = [pscustomobject]@{
                Hash  = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
                Bytes = $f.Length
            }
        }
        return $h
    }

    $a = Mapa $versionAnterior $versionNueva.Name
    $n = Mapa $versionNueva $versionNueva.Name
    $nuevos = @($n.Keys | Where-Object { -not $a.ContainsKey($_) } | Sort-Object)
    $eliminados = @($a.Keys | Where-Object { -not $n.ContainsKey($_) } | Sort-Object)
    $modificados = @($a.Keys | Where-Object { $n.ContainsKey($_) -and $n[$_].Hash -ne $a[$_].Hash } | Sort-Object)
    $iguales = @($a.Keys | Where-Object { $n.ContainsKey($_) -and $n[$_].Hash -eq $a[$_].Hash }).Count
    $hayDiferencias = ($nuevos.Count + $eliminados.Count + $modificados.Count) -gt 0

    $o = [char]0x00F3   # o con tilde
    $e = [char]0x00E9   # e con tilde
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append("# Diferencias con la versi${o}n revisada`n`n")
    [void]$sb.Append("- **Versi${o}n revisada:** " + (Resolve-Path -LiteralPath $Anterior).Path + "`n")
    [void]$sb.Append("- **Versi${o}n nueva:** " + (Resolve-Path -LiteralPath $Nueva).Path + "`n")
    [void]$sb.Append("- **Carpetas excluidas:** " + ($excl -join ", ") + "`n")
    if ($hayDiferencias) {
        [void]$sb.Append("- **Resumen:** $($nuevos.Count) nuevos, $($eliminados.Count) eliminados, $($modificados.Count) modificados y $iguales sin cambios.`n")
        if ($nuevos.Count -gt 0) {
            [void]$sb.Append("`n## Nuevos`n")
            foreach ($f in $nuevos) { [void]$sb.Append('- `' + $f + '` (' + $n[$f].Bytes + " bytes)`n") }
        }
        if ($eliminados.Count -gt 0) {
            [void]$sb.Append("`n## Eliminados`n")
            foreach ($f in $eliminados) { [void]$sb.Append('- `' + $f + '`' + "`n") }
        }
        if ($modificados.Count -gt 0) {
            [void]$sb.Append("`n## Modificados`n")
            foreach ($f in $modificados) { [void]$sb.Append('- `' + $f + '` (' + $a[$f].Bytes + " -> " + $n[$f].Bytes + " bytes)`n") }
        }
    }
    else {
        [void]$sb.Append("- **Resumen:** las dos versiones son id${e}nticas ($iguales ficheros iguales).`n")
    }

    $dir = Split-Path -Parent $Salida
    if ($dir -ne "" -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    [System.IO.File]::WriteAllText($Salida, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

    Write-Output "NUEVOS $($nuevos.Count) | ELIMINADOS $($eliminados.Count) | MODIFICADOS $($modificados.Count) | IGUALES $iguales -> $Salida"
    if ($hayDiferencias) { exit 0 } else { exit 3 }
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
