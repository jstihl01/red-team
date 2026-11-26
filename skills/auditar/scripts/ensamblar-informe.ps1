# Ensambla INFORME.md copiando literalmente los hallazgos verificados por el juez y el supervisor.
# Compatible con Windows PowerShell 5.1 y PowerShell 7. El fichero es ASCII a proposito: PowerShell 5.1 lee los scripts sin BOM como ANSI.
#
# Uso:
#   pwsh -NoProfile -File ensamblar-informe.ps1 `
#     -Revision <carpeta de la revision> -Cabecera <md> -Cola <md> [-Reemplazos <md>] [-Quitar "ID1,ID2"] [-Estado <md>]
# -Estado (modo nueva version): tabla "Estado de hallazgos anteriores" ya corregida, con su encabezado "## ...".
#   Si se omite, se toma la seccion que trae el juez en 10-juez*.md. Se inserta tras los hallazgos.
#
# Orden de prioridad para cada hallazgo: Reemplazos > supervisor (20-supervisor.md) > juez (10-juez*.md).
# -Quitar elimina IDs (por ejemplo, los que el supervisor fusiono en otro hallazgo).

param(
    [Parameter(Mandatory = $true)][string]$Revision,
    [Parameter(Mandatory = $true)][string]$Cabecera,
    [Parameter(Mandatory = $true)][string]$Cola,
    [string]$Reemplazos = "",
    [string]$Estado = "",
    [string]$Quitar = ""
)
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Leer([string]$ruta) { [System.IO.File]::ReadAllText($ruta, [System.Text.Encoding]::UTF8) }

function Seccion([string]$texto, [string]$inicio, [string]$fin) {
    $m = [regex]::Match($texto, "(?ms)^" + [regex]::Escape($inicio) + "[^\n]*\n(.*?)(?=^" + [regex]::Escape($fin) + "|\z)")
    if ($m.Success) { return $m.Groups[1].Value } else { return "" }
}

function Hallazgos([string]$bloque) {
    $lista = New-Object System.Collections.ArrayList
    foreach ($trozo in [regex]::Split($bloque, "(?m)^(?=### )")) {
        $t = $trozo.Trim("`r", "`n")
        if ($t.StartsWith("### ")) {
            $id = ($t.Substring(4) -split (" " + [char]0x00B7 + " "))[0].Trim()
            [void]$lista.Add([pscustomobject]@{ Id = $id; Texto = $t })
        }
    }
    return $lista
}

# 1. Hallazgos del juez (uno o varios lotes), en su orden.
$final = New-Object System.Collections.ArrayList
$vistos = @{}
$lotes = @(Get-ChildItem -LiteralPath $Revision -Filter "10-juez*.md" -File | Sort-Object Name)
if ($lotes.Count -eq 0) { throw "No se encontraron ficheros 10-juez*.md en $Revision" }
foreach ($f in $lotes) {
    foreach ($h in Hallazgos (Seccion (Leer $f.FullName) "## Hallazgos confirmados" "## Hallazgos descartados")) {
        if (-not $vistos.ContainsKey($h.Id)) { $vistos[$h.Id] = $true; [void]$final.Add($h) }
    }
}

# 2. Sustituciones y altas: primero el supervisor, luego los reemplazos del director.
$fuentes = @()
$sup = Join-Path $Revision "20-supervisor.md"
if (Test-Path -LiteralPath $sup -PathType Leaf) { $fuentes += ,(Hallazgos (Seccion (Leer $sup) "## Hallazgos rehabilitados" "## Puntos ciegos")) }
if ($Reemplazos -ne "") { $fuentes += ,(Hallazgos (Leer $Reemplazos)) }
foreach ($fuente in $fuentes) {
    foreach ($h in $fuente) {
        $i = -1
        for ($k = 0; $k -lt $final.Count; $k++) { if ($final[$k].Id -eq $h.Id) { $i = $k; break } }
        if ($i -ge 0) { $final[$i] = $h } else { [void]$final.Add($h) }
    }
}

# 3. Quitar los IDs indicados.
$quitar = @($Quitar -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
$final = @($final | Where-Object { $quitar -notcontains $_.Id })

# 4. Agrupar por severidad.
$i = [char]0x00ED
$grupos = [ordered]@{ "Cr" = @(); "Al" = @(); "Me" = @(); "Ba" = @(); "No" = @() }
$titulos = @{ "Cr" = "Cr${i}ticos"; "Al" = "Altos"; "Me" = "Medios"; "Ba" = "Bajos"; "No" = "Notas" }
foreach ($h in $final) {
    $m = [regex]::Match($h.Texto, "\*\*Severidad:\*\*\s*(\w+)")
    if (-not $m.Success) { throw "Hallazgo sin severidad: $($h.Id)" }
    $clave = $m.Groups[1].Value.Substring(0, 2)
    if (-not $grupos.Contains($clave)) { throw "Severidad desconocida en $($h.Id): $($m.Groups[1].Value)" }
    $grupos[$clave] += $h
}

# 4b. Estado de hallazgos anteriores (modo nueva version): fichero indicado o seccion del juez.
$estadoTexto = ""
if ($Estado -ne "") {
    $estadoTexto = (Leer $Estado).Trim("`r", "`n")
}
else {
    foreach ($f in $lotes) {
        $s = Seccion (Leer $f.FullName) "## Estado de hallazgos anteriores" "## Huecos de cobertura"
        if ($s.Trim() -ne "") {
            $estadoTexto = "## Estado de hallazgos anteriores (verificado)`n`n" + $s.Trim("`r", "`n")
            break
        }
    }
}

# 5. Componer y escribir.
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append((Leer $Cabecera).TrimEnd()).Append("`n`n## Hallazgos`n`n")
if ($final.Count -eq 0) { [void]$sb.Append("Ninguno confirmado.`n`n") }
foreach ($clave in $grupos.Keys) {
    if ($grupos[$clave].Count -eq 0) { continue }
    [void]$sb.Append("### $($titulos[$clave])`n`n")
    foreach ($h in $grupos[$clave]) {
        $texto = [regex]::Replace($h.Texto, "^### ", "#### ")
        [void]$sb.Append($texto.TrimEnd()).Append("`n`n")
    }
}
if ($estadoTexto -ne "") { [void]$sb.Append($estadoTexto).Append("`n`n") }
[void]$sb.Append((Leer $Cola).TrimStart())
[System.IO.File]::WriteAllText((Join-Path $Revision "INFORME.md"), $sb.ToString(), $utf8)

$total = 0
foreach ($clave in $grupos.Keys) {
    $total += $grupos[$clave].Count
    Write-Output ("{0,-7} {1,3}  {2}" -f $titulos[$clave], $grupos[$clave].Count, (($grupos[$clave] | ForEach-Object { $_.Id }) -join " "))
}
Write-Output ("Estado de hallazgos anteriores incluido: " + $(if ($estadoTexto -ne "") { "si" } else { "no" }))
Write-Output "TOTAL $total -> $(Join-Path $Revision 'INFORME.md')"
