param(
    [string]$GameRoot = 'D:\Games !\GWENT - Rogue Mage',
    [string]$OutputZip = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'RogueMage_MapSource.zip')
)

$ErrorActionPreference = 'Stop'
$streaming = Join-Path $GameRoot 'RogueMage_Data\StreamingAssets'
if (-not (Test-Path -LiteralPath $streaming)) {
    throw "StreamingAssets not found: $streaming`nEdit -GameRoot to match your Rogue Mage installation folder."
}

$stage = Join-Path $env:TEMP ("RogueMage_MapSource_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage -Force | Out-Null
$copied = New-Object System.Collections.Generic.List[string]
$missing = New-Object System.Collections.Generic.List[string]

function Copy-RelativeFile([string]$relativePath) {
    $source = Join-Path $streaming $relativePath
    if (Test-Path -LiteralPath $source -PathType Leaf) {
        $destination = Join-Path $stage $relativePath
        $destinationDir = Split-Path -Parent $destination
        New-Item -ItemType Directory -Path $destinationDir -Force | Out-Null
        Copy-Item -LiteralPath $source -Destination $destination -Force
        $copied.Add($relativePath)
    } else {
        $missing.Add($relativePath)
    }
}

# Map definitions, bundle index and Adventure map resources.
$files = @(
    'FTUX__FTUX_Adventure.json',
    'bundledassets.json',
    'bundledassets_build',
    'bundledassets_build.manifest',
    'bundledassets\adventure\mapvisuals',
    'bundledassets\adventure\mapvisuals.manifest',
    'bundledassets\adventure\fogofwar',
    'bundledassets\adventure\fogofwar.manifest',
    'bundledassets\gui\prefabs\adventure',
    'bundledassets\gui\prefabs\adventure.manifest',
    'bundledassets\gui\prefabs\map',
    'bundledassets\gui\prefabs\map.manifest',
    'bundledassets\gui\spriteatlases\map',
    'bundledassets\gui\spriteatlases\map.manifest',
    'bundledassets\gui\spriteatlases\high\adventure',
    'bundledassets\gui\spriteatlases\high\adventure.manifest',
    'bundledassets\timeline_assets\transition_exploration_mapnode_directorwrapper',
    'bundledassets\timeline_assets\transition_exploration_mapnode_directorwrapper.manifest'
)
foreach ($file in $files) { Copy-RelativeFile $file }

# Adventure event icon atlases (the numbered bundles are separate files).
$eventAtlasDir = Join-Path $streaming 'bundledassets\gui\spriteatlases\high'
if (Test-Path -LiteralPath $eventAtlasDir -PathType Container) {
    Get-ChildItem -LiteralPath $eventAtlasDir -File |
        Where-Object { $_.Name -like 'adventureevents*' } |
        ForEach-Object {
            $relative = 'bundledassets\gui\spriteatlases\high\' + $_.Name
            Copy-RelativeFile $relative
        }
} else {
    $missing.Add('bundledassets\gui\spriteatlases\high\adventureevents*')
}

if (Test-Path -LiteralPath $OutputZip) {
    $base = [IO.Path]::Combine([IO.Path]::GetDirectoryName($OutputZip), [IO.Path]::GetFileNameWithoutExtension($OutputZip))
    $ext = [IO.Path]::GetExtension($OutputZip)
    $OutputZip = $base + '_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + $ext
}

try {
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $OutputZip -CompressionLevel Optimal
} finally {
    Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host 'Rogue Mage map-source package created:' -ForegroundColor Green
Write-Host $OutputZip
Write-Host ("Files copied: " + $copied.Count)
if ($missing.Count -gt 0) {
    Write-Host ("Not found (may differ by game build): " + $missing.Count) -ForegroundColor Yellow
    $missing | ForEach-Object { Write-Host ('  - ' + $_) -ForegroundColor Yellow }
}
Write-Host 'The script only reads and copies files; it does not modify the game installation.'
