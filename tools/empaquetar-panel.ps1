param(
    [string]$Origen = "build\web",
    [string]$Destino = "dist\novus-panel.zip"
)

# Empaqueta el panel web con rutas internas en formato ZIP correcto
# (barras "/"). Compress-Archive en Windows puede escribir "\" y romper
# los assets al desplegar en Netlify/Vercel.

$ErrorActionPreference = "Stop"
$root = (Resolve-Path $Origen).Path

if (-not (Test-Path $root)) {
    throw "No existe $root. Compila primero: flutter build web --release -t lib/admin/main.dart"
}

$destinoDir = Split-Path -Parent $Destino
if ($destinoDir -and -not (Test-Path $destinoDir)) {
    New-Item -ItemType Directory -Path $destinoDir | Out-Null
}

if (Test-Path $Destino) {
    Remove-Item $Destino -Force
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open($Destino, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem $root -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length + 1).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip,
            $_.FullName,
            $rel,
            [System.IO.Compression.CompressionLevel]::Optimal
        ) | Out-Null
    }
}
finally {
    $zip.Dispose()
}

$info = Get-Item $Destino
Write-Host "Panel empaquetado: $($info.FullName) ($([math]::Round($info.Length / 1MB, 1)) MB)"
