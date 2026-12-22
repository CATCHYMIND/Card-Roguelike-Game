[CmdletBinding()]
param(
    [string[]]$SourceRoots = @(
        'G:\GWENT\Info\Project DLC\Adventure_Analysis',
        'G:\GWENT\Info\Project DLC\RogueMage_MapSource',
        'G:\GWENT\Info\#Project_Prebuild_v0.3'
    ),
    [string]$CardId = '112103',
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'GWENT_Geralt_AbilityTrace_v0.2.1')
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Create a unique output folder; never write into source roots or game folders.
if (Test-Path -LiteralPath $OutputDirectory) {
    $OutputDirectory = $OutputDirectory + '_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
}
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

$findings = New-Object 'System.Collections.Generic.List[object]'
$archiveInventory = New-Object 'System.Collections.Generic.List[object]'
$scanErrors = New-Object 'System.Collections.Generic.List[object]'
$sourceInventory = New-Object 'System.Collections.Generic.List[object]'
$scannedLooseFiles = 0
$scannedArchiveEntries = 0
$archivesFound = 0

$textExtensions = @('.xml', '.json', '.csv', '.txt', '.md', '.yaml', '.yml', '.config', '.bytes', '.sql', '.ini', '.properties')
$needles = @(
    $CardId,
    'GetVarNode',
    'FilterCardPowerNode',
    'FilterCardListNode',
    'DestroyCardsNode',
    'RequestCardTargetsNode',
    'PlayedTrigger'
)

function Get-ShortSnippet {
    param(
        [string[]]$Lines,
        [int]$Index,
        [int]$Before = 3,
        [int]$After = 5,
        [int]$MaxChars = 1800
    )
    if ($null -eq $Lines -or $Lines.Length -eq 0) { return '' }
    $start = [Math]::Max(0, $Index - $Before)
    $end = [Math]::Min($Lines.Length - 1, $Index + $After)
    if ($start -eq $end) {
        $snippetText = [string]$Lines[$start]
    } else {
        $snippetText = (($Lines[$start..$end]) -join "`n")
    }
    if ($snippetText.Length -gt $MaxChars) {
        $snippetText = $snippetText.Substring(0, $MaxChars) + ' ... [TRUNCATED]'
    }
    return $snippetText
}

function Add-TextMatches {
    param(
        [string]$SourceRoot,
        [string]$FilePath,
        [string]$Container,
        [string]$Text,
        [long]$Length
    )
    if ([string]::IsNullOrWhiteSpace($Text)) { return }

    [string[]]$lines = $Text -split "`r?`n"
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $matched = New-Object 'System.Collections.Generic.List[string]'
        foreach ($needle in $needles) {
            if ($lines[$i].IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
                [void]$matched.Add([string]$needle)
            }
        }
        if ($matched.Count -gt 0) {
            # IMPORTANT: Convert generic List to an ordinary array before using pipeline operators.
            # This avoids the Windows PowerShell 5.1 "Argument types do not match" binder error.
            [string[]]$matchedArray = $matched.ToArray()
            [string[]]$matchedTokens = @($matchedArray | Sort-Object -Unique)
            $snippet = Get-ShortSnippet -Lines $lines -Index $i
            $isCardIdHit = ($matchedTokens -contains $CardId)
            $isLikelyDefinition = $isCardIdHit -and (
                $FilePath -match '(?i)abilit|definition|graph|template|card' -or
                $Container -match '(?i)abilit|definition|graph|template|card'
            )
            [void]$findings.Add([pscustomobject]@{
                sourceRoot = $SourceRoot
                filePath = $FilePath
                containerEntry = $Container
                byteLength = $Length
                lineIndex = $i
                matchedTokens = $matchedTokens
                containsCardId = [bool]$isCardIdHit
                likelyDefinitionSource = [bool]$isLikelyDefinition
                snippet = $snippet
            })
        }
    }
}

function Read-TextStream {
    param([System.IO.Stream]$Stream)
    $reader = New-Object System.IO.StreamReader($Stream, [System.Text.Encoding]::UTF8, $true)
    try {
        return $reader.ReadToEnd()
    } finally {
        $reader.Dispose()
    }
}

function Write-Utf8Text {
    param([string]$Path, [string[]]$Lines)
    # UTF-8 BOM is intentional for reliable display in Windows PowerShell 5.1 / Notepad.
    Set-Content -LiteralPath $Path -Value $Lines -Encoding UTF8
}

Write-Host 'GWENT Geralt Ability Trace v0.2.1' -ForegroundColor Cyan
Write-Host 'Mode: READ-ONLY. Source files and game installations will not be modified.'
Write-Host "Card ID: $CardId"
Write-Host "Output: $OutputDirectory`n"

try {
    # 1) Inventory source roots and scan loose text/data files.
    foreach ($root in $SourceRoots) {
        $rootExists = Test-Path -LiteralPath $root -PathType Container
        $topLevelCount = 0
        if ($rootExists) {
            $topLevelCount = @(Get-ChildItem -LiteralPath $root -Force -ErrorAction SilentlyContinue).Count
        }
        [void]$sourceInventory.Add([pscustomobject]@{
            path = $root
            exists = [bool]$rootExists
            topLevelCount = $topLevelCount
        })

        if (-not $rootExists) {
            [void]$scanErrors.Add([pscustomobject]@{ path = $root; stage = 'root'; error = 'Source root not found' })
            Write-Warning "Source root not found: $root"
            continue
        }

        Write-Host "Scanning source root: $root" -ForegroundColor Yellow
        $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue)
        foreach ($file in $files) {
            if ($textExtensions -notcontains $file.Extension.ToLowerInvariant()) { continue }
            if ($file.Length -le 0 -or $file.Length -gt 30000000) { continue }
            try {
                $text = [System.IO.File]::ReadAllText($file.FullName)
                $scannedLooseFiles++
                Add-TextMatches -SourceRoot $root -FilePath $file.FullName -Container '' -Text $text -Length $file.Length
            } catch {
                [void]$scanErrors.Add([pscustomobject]@{ path = $file.FullName; stage = 'loose-text'; error = $_.Exception.Message })
            }
        }
    }

    # 2) Find ZIP files in the known roots and scan only clearly textual entries.
    $zipPathList = New-Object 'System.Collections.Generic.List[string]'
    foreach ($root in $SourceRoots) {
        if (Test-Path -LiteralPath $root -PathType Container) {
            $foundZips = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -Filter '*.zip' -ErrorAction SilentlyContinue)
            foreach ($z in $foundZips) { [void]$zipPathList.Add($z.FullName) }
        }
    }
    # Convert List[string] to a normal array before Sort-Object (PowerShell 5.1 safety).
    [string[]]$zipPathArray = $zipPathList.ToArray()
    [string[]]$zipPaths = @($zipPathArray | Sort-Object -Unique)

    foreach ($zipPath in $zipPaths) {
        $archivesFound++
        $zip = $null
        $entryCount = 0
        $textEntryCount = 0
        $matchedEntryCount = 0
        $skippedNonTextCount = 0
        $skippedSizeCount = 0
        $entryNameSamples = New-Object 'System.Collections.Generic.List[string]'
        try {
            $zip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
            foreach ($entry in $zip.Entries) {
                if ([string]::IsNullOrWhiteSpace($entry.Name)) { continue }
                $entryCount++
                if ($entryNameSamples.Count -lt 12) {
                    [void]$entryNameSamples.Add(('{0} | {1} bytes' -f $entry.FullName, $entry.Length))
                }
                $ext = [System.IO.Path]::GetExtension($entry.FullName).ToLowerInvariant()
                if ($textExtensions -notcontains $ext) {
                    $skippedNonTextCount++
                    continue
                }
                if ($entry.Length -le 0 -or $entry.Length -gt 25000000) {
                    $skippedSizeCount++
                    continue
                }
                try {
                    $stream = $entry.Open()
                    try { $text = Read-TextStream -Stream $stream }
                    finally { $stream.Dispose() }
                    $textEntryCount++
                    $beforeCount = $findings.Count
                    Add-TextMatches -SourceRoot ([System.IO.Path]::GetDirectoryName($zipPath)) -FilePath $zipPath -Container $entry.FullName -Text $text -Length $entry.Length
                    if ($findings.Count -gt $beforeCount) { $matchedEntryCount++ }
                    $scannedArchiveEntries++
                } catch {
                    [void]$scanErrors.Add([pscustomobject]@{ path = $zipPath; stage = ('zip-entry:' + $entry.FullName); error = $_.Exception.Message })
                }
            }
        } catch {
            [void]$scanErrors.Add([pscustomobject]@{ path = $zipPath; stage = 'zip-open'; error = $_.Exception.Message })
        } finally {
            if ($null -ne $zip) { $zip.Dispose() }
        }

        [string[]]$entrySamples = $entryNameSamples.ToArray()
        [void]$archiveInventory.Add([pscustomobject]@{
            archivePath = $zipPath
            entryCount = $entryCount
            textEntriesScanned = $textEntryCount
            entriesWithMatches = $matchedEntryCount
            skippedNonTextEntries = $skippedNonTextCount
            skippedBySize = $skippedSizeCount
            entryNameSamples = $entrySamples
            interpretation = if ($textEntryCount -eq 0 -and $entryCount -gt 0) { 'Archive contains no recognized text entries; likely binary asset/container. Not decoded by this read-only text tracer.' } else { 'Text entries scanned where applicable.' }
        })
        Write-Host ("Archive: {0} | entries={1} | text={2} | matched={3} | non-text skipped={4}" -f $zipPath, $entryCount, $textEntryCount, $matchedEntryCount, $skippedNonTextCount)
    }

    # 3) CRITICAL FIX: never pipe a Generic.List directly into Sort-Object / Where-Object.
    # The previous v0.2.0 script failed here on Windows PowerShell 5.1 when the list was empty.
    [object[]]$findingArray = $findings.ToArray()
    if ($findingArray.Length -gt 0) {
        $uniqueFindings = @($findingArray | Sort-Object filePath, containerEntry, lineIndex -Unique)
    } else {
        $uniqueFindings = @()
    }
    $cardIdFindings = @($uniqueFindings | Where-Object { $_.containsCardId })
    $definitionFindings = @($uniqueFindings | Where-Object { $_.likelyDefinitionSource })
    [object[]]$archiveInventoryArray = $archiveInventory.ToArray()
    [object[]]$scanErrorsArray = $scanErrors.ToArray()
    [object[]]$sourceInventoryArray = $sourceInventory.ToArray()

    $result = [ordered]@{
        timestamp = (Get-Date).ToString('o')
        toolVersion = '0.2.1'
        mode = 'READ_ONLY_SOURCE_AND_ARCHIVE_TRACE'
        card = [ordered]@{
            templateId = $CardId
            name = 'Geralt of Rivia'
            knownText = 'Deploy: Destroy an enemy unit with {power} or more power.'
            knownNodeReferences = @('DestroyCardsNode','FilterCardListNode','FilterCardPowerNode','GetAbilityOwnerNode','GetCardsNode','GetOwnerOpponentPlayerIdNode','GetVarNode','PlayedTrigger','RequestCardTargetsNode')
        }
        sourceRoots = @($SourceRoots)
        sourceInventory = @($sourceInventoryArray)
        scan = [ordered]@{
            looseTextFilesScanned = $scannedLooseFiles
            zipArchivesFound = $archivesFound
            archiveTextEntriesScanned = $scannedArchiveEntries
            uniqueMatches = $uniqueFindings.Count
            cardIdMatches = $cardIdFindings.Count
            likelyDefinitionMatches = $definitionFindings.Count
            errors = $scanErrorsArray.Count
        }
        archiveInventory = @($archiveInventoryArray)
        matches = @($uniqueFindings)
        errors = @($scanErrorsArray)
        interpretation = [ordered]@{
            thresholdValueResolved = $false
            graphExecutionOrderResolved = $false
            targetSelectionSemanticsResolved = $false
            runtimeExecutionProven = $false
            archiveWithZeroTextEntries = [bool](@($archiveInventoryArray | Where-Object { $_.entryCount -gt 0 -and $_.textEntriesScanned -eq 0 }).Count -gt 0)
            nextStep = 'Inspect the listed file/entry names. If the matching source is stored in a Unity AssetBundle or opaque binary container, use a compatible read-only AssetBundle inspection workflow before attempting any runtime integration.'
            warning = 'A match in a CSV catalog or compatibility matrix is metadata evidence, not proof that the Unity runtime loads or executes the card.'
        }
    }

    $jsonPath = Join-Path $OutputDirectory 'GERALT_112103_ABILITY_TRACE.json'
    $txtPath = Join-Path $OutputDirectory 'GERALT_112103_ABILITY_TRACE.txt'
    $inventoryPath = Join-Path $OutputDirectory 'ZIP_ARCHIVE_INVENTORY.csv'
    $matchesPath = Join-Path $OutputDirectory 'MATCHES.csv'
    $sourceInventoryPath = Join-Path $OutputDirectory 'SOURCE_INVENTORY.csv'

    $result | ConvertTo-Json -Depth 14 | Set-Content -LiteralPath $jsonPath -Encoding UTF8

    if ($archiveInventoryArray.Length -gt 0) {
        $archiveInventoryArray | Export-Csv -LiteralPath $inventoryPath -NoTypeInformation -Encoding UTF8
    } else {
        'archivePath,entryCount,textEntriesScanned,entriesWithMatches,skippedNonTextEntries,skippedBySize,entryNameSamples,interpretation' | Set-Content -LiteralPath $inventoryPath -Encoding UTF8
    }
    if ($uniqueFindings.Count -gt 0) {
        $uniqueFindings | Select-Object sourceRoot,filePath,containerEntry,byteLength,lineIndex,containsCardId,likelyDefinitionSource,@{n='matchedTokens';e={$_.matchedTokens -join ';'}},snippet | Export-Csv -LiteralPath $matchesPath -NoTypeInformation -Encoding UTF8
    } else {
        'sourceRoot,filePath,containerEntry,byteLength,lineIndex,containsCardId,likelyDefinitionSource,matchedTokens,snippet' | Set-Content -LiteralPath $matchesPath -Encoding UTF8
    }
    if ($sourceInventoryArray.Length -gt 0) {
        $sourceInventoryArray | Export-Csv -LiteralPath $sourceInventoryPath -NoTypeInformation -Encoding UTF8
    } else {
        'path,exists,topLevelCount' | Set-Content -LiteralPath $sourceInventoryPath -Encoding UTF8
    }

    $summaryLines = New-Object 'System.Collections.Generic.List[string]'
    [void]$summaryLines.Add('GWENT SOURCE TRACE — GERALT OF RIVIA 112103 — v0.2.1')
    [void]$summaryLines.Add(('Timestamp: ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')))
    [void]$summaryLines.Add('Mode: READ-ONLY. No game or source files were modified.')
    [void]$summaryLines.Add(('Loose text files scanned: ' + $scannedLooseFiles))
    [void]$summaryLines.Add(('ZIP archives found: ' + $archivesFound))
    [void]$summaryLines.Add(('Text entries inside ZIP archives scanned: ' + $scannedArchiveEntries))
    [void]$summaryLines.Add(('Unique matches: ' + $uniqueFindings.Count))
    [void]$summaryLines.Add(('Card ID matches: ' + $cardIdFindings.Count))
    [void]$summaryLines.Add(('Likely definition-source matches: ' + $definitionFindings.Count))
    [void]$summaryLines.Add(('Scan errors: ' + $scanErrorsArray.Count))
    [void]$summaryLines.Add('')
    [void]$summaryLines.Add('===== ARCHIVE INVENTORY =====')
    foreach ($a in $archiveInventoryArray) {
        [void]$summaryLines.Add(('ARCHIVE: {0} | entries={1} | text={2} | matches={3} | skipped non-text={4}' -f $a.archivePath, $a.entryCount, $a.textEntriesScanned, $a.entriesWithMatches, $a.skippedNonTextEntries))
        foreach ($sample in $a.entryNameSamples) { [void]$summaryLines.Add(('  ENTRY: ' + $sample)) }
        [void]$summaryLines.Add(('  NOTE: ' + $a.interpretation))
    }
    [void]$summaryLines.Add('')
    [void]$summaryLines.Add('===== MATCHES =====')
    foreach ($m in $uniqueFindings) {
        [void]$summaryLines.Add('FILE: ' + $m.filePath)
        if ($m.containerEntry) { [void]$summaryLines.Add('ZIP ENTRY: ' + $m.containerEntry) }
        [void]$summaryLines.Add('LINE INDEX: ' + $m.lineIndex)
        [void]$summaryLines.Add('TOKENS: ' + ($m.matchedTokens -join ', '))
        [void]$summaryLines.Add('LIKELY DEFINITION: ' + $m.likelyDefinitionSource)
        [void]$summaryLines.Add('---')
        [void]$summaryLines.Add($m.snippet)
        [void]$summaryLines.Add('--- END MATCH ---')
        [void]$summaryLines.Add('')
    }
    if ($scanErrorsArray.Length -gt 0) {
        [void]$summaryLines.Add('===== ERRORS =====')
        foreach ($e in $scanErrorsArray) { [void]$summaryLines.Add(($e.stage + ' | ' + $e.path + ' | ' + $e.error)) }
    }
    [void]$summaryLines.Add('')
    [void]$summaryLines.Add('LIMITATION: This scan searches source text and text entries inside ZIP archives. It does not decode proprietary Unity AssetBundles, patch binaries, load cards into the game, execute abilities, or complete a battle.')
    [void]$summaryLines.Add('NEXT: Inspect archive entry names and locate the full Ability definition/graph. Resolve {power} before writing the independent behavior harness.')
    [string[]]$summaryArray = $summaryLines.ToArray()
    Write-Utf8Text -Path $txtPath -Lines $summaryArray

    # Manifest helps a future chat resume without repeating this investigation.
    $manifestLines = @(
        'GWENT Geralt Ability Trace v0.2.1 package contents',
        'Tool: 01_TOOL\Trace_Geralt_Ability_From_Archives.ps1',
        'Launcher: 01_TOOL\Run_Geralt_Ability_Trace.bat',
        'Results: GERALT_112103_ABILITY_TRACE.json/.txt, MATCHES.csv, ZIP_ARCHIVE_INVENTORY.csv, SOURCE_INVENTORY.csv',
        'Checkpoint: 02_CHECKPOINT\CHECKPOINT_FA.md',
        'PowerShell 5.1 fix: Generic.List instances are converted with .ToArray() before pipeline operations.',
        'Read-only: source roots and game installations are not modified.'
    )
    Write-Utf8Text -Path (Join-Path $OutputDirectory 'PACKAGE_CONTENTS.txt') -Lines $manifestLines

    $zipOutputPath = $OutputDirectory + '.zip'
    if (Test-Path -LiteralPath $zipOutputPath) {
        $zipOutputPath = $OutputDirectory + '_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.zip'
    }
    [System.IO.Compression.ZipFile]::CreateFromDirectory($OutputDirectory, $zipOutputPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)

    Write-Host ''
    Write-Host '===== RESULT =====' -ForegroundColor Cyan
    Write-Host "Card ID matches: $($cardIdFindings.Count)"
    Write-Host "Likely definition matches: $($definitionFindings.Count)"
    Write-Host "ZIP archives scanned: $archivesFound"
    Write-Host "Text archive entries scanned: $scannedArchiveEntries"
    Write-Host "Errors: $($scanErrorsArray.Count)"
    Write-Host "Output: $OutputDirectory" -ForegroundColor Green
    Write-Host "Result ZIP: $zipOutputPath" -ForegroundColor Green
} catch {
    $fatalText = @(
        'FATAL ERROR in GWENT Geralt Ability Trace v0.2.1',
        ('Timestamp: ' + (Get-Date).ToString('o')),
        ('Message: ' + $_.Exception.Message),
        ('Position: ' + $_.InvocationInfo.PositionMessage),
        'The output folder is retained so the failure is not an empty/vanishing result.'
    )
    Set-Content -LiteralPath (Join-Path $OutputDirectory 'FATAL_ERROR.txt') -Value $fatalText -Encoding UTF8
    Write-Host ''
    Write-Host 'Trace stopped. A FATAL_ERROR.txt file was saved in the output folder.' -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
