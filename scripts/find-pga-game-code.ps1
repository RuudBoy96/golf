# Find a Tiger Woods PGA Tour 2004 CD/product key on this Windows PC.
# Paste into PowerShell on Karen's PC, or run:
#   powershell -ExecutionPolicy Bypass -File .\scripts\find-pga-game-code.ps1

$ErrorActionPreference = 'SilentlyContinue'
$folder = 'C:\Users\Karen\Downloads\PGA 2004'
$keyPattern = '(?i)(cd[\s-]?key|serial|product[\s-]?key|registration|reg[\s-]?code)|\b[A-Z0-9]{4,5}(?:-[A-Z0-9]{4,5}){3,5}\b'
$found = $false

function Show-KeyLines {
    param($text, $source)
    $lines = ($text -split "`r?`n") | Where-Object { $_ -match $keyPattern } | Select-Object -First 20
    if ($lines) {
        $script:found = $true
        Write-Host ""
        Write-Host "--- $source ---"
        $lines | ForEach-Object { Write-Host $_ }
    }
}

Write-Host "=== 1) Windows registry (EA stores the key here AFTER a successful install) ==="
$roots = @(
    'HKLM:\SOFTWARE\Electronic Arts',
    'HKLM:\SOFTWARE\WOW6432Node\Electronic Arts',
    'HKLM:\SOFTWARE\EA Sports',
    'HKLM:\SOFTWARE\WOW6432Node\EA Sports',
    'HKCU:\SOFTWARE\Electronic Arts',
    'HKCU:\SOFTWARE\WOW6432Node\Electronic Arts'
)
$ergcHits = @()
foreach ($root in $roots) {
    if (-not (Test-Path -LiteralPath $root)) { continue }
    Get-ChildItem -LiteralPath $root -Recurse | Where-Object {
        $_.PSChildName -eq 'ergc' -or $_.Name -match 'Tiger Woods|PGA TOUR 2004|PGA TOUR 04'
    } | ForEach-Object {
        $path = $_.PSPath
        $name = $_.Name
        $vals = Get-ItemProperty -LiteralPath $path
        $vals.PSObject.Properties | Where-Object {
            $_.Name -notmatch '^PS' -and $null -ne $_.Value -and [string]$_.Value -ne ''
        } | ForEach-Object {
            $ergcHits += [pscustomobject]@{ Path = $name; Name = $_.Name; Value = [string]$_.Value }
        }
        if ($vals.'(default)') {
            $ergcHits += [pscustomobject]@{ Path = $name; Name = '(Default)'; Value = [string]$vals.'(default)' }
        }
    }
}

# Also search the registry for the ergc key name anywhere under HKLM/HKCU Software.
Get-ChildItem -Path 'HKLM:\SOFTWARE','HKLM:\SOFTWARE\WOW6432Node','HKCU:\SOFTWARE' -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq 'ergc' } |
    ForEach-Object {
        $item = Get-Item $_.PSPath
        $default = $item.GetValue('')
        if ($default) {
            $ergcHits += [pscustomobject]@{ Path = $_.Name; Name = '(Default)'; Value = [string]$default }
        }
        foreach ($vn in $item.GetValueNames()) {
            $ergcHits += [pscustomobject]@{ Path = $_.Name; Name = $vn; Value = [string]$item.GetValue($vn) }
        }
    }

$ergcHits = $ergcHits | Sort-Object Path, Name, Value -Unique
if ($ergcHits) {
    $found = $true
    $ergcHits | Format-Table -AutoSize | Out-String | Write-Host
    Write-Host "If the value has no dashes, group it as XXXX-XXXX-XXXX-XXXX-XXXX (5 groups of 4)."
} else {
    Write-Host "No EA 'ergc' CD key found in the registry. The game was probably never installed on this PC."
}

Write-Host ""
Write-Host "=== 2) Downloads folder listing ==="
if (-not (Test-Path -LiteralPath $folder)) {
    Write-Host "Folder not found: $folder"
    Write-Host "Nearby names in Downloads:"
    Get-ChildItem -LiteralPath 'C:\Users\Karen\Downloads' |
        Where-Object { $_.Name -match 'pga|golf|tiger|2004|ea' } |
        ForEach-Object { Write-Host ("  " + $_.FullName) }
} else {
    Get-ChildItem -LiteralPath $folder -Recurse -File |
        Select-Object FullName, Length, LastWriteTime |
        Format-Table -AutoSize | Out-String | Write-Host

    Write-Host "=== 3) Text files that might contain a key ==="
    Get-ChildItem -LiteralPath $folder -Recurse -File |
        Where-Object { $_.Extension -match '\.(txt|nfo|ini|cfg|html|htm|rtf|log|doc|csv|url|md)$' -or $_.Name -match '(?i)key|serial|readme|cd|crack|nfo' } |
        ForEach-Object {
            try { Show-KeyLines -text (Get-Content -LiteralPath $_.FullName -Raw) -source $_.FullName } catch {}
        }

    Write-Host ""
    Write-Host "=== 4) Inside zip archives ==="
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Get-ChildItem -LiteralPath $folder -Recurse -File -Filter *.zip | ForEach-Object {
        $zipPath = $_.FullName
        try {
            $zip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
            foreach ($entry in $zip.Entries) {
                if ($entry.FullName -match '(?i)\.(txt|nfo|ini|cfg|html|htm|rtf|log|url)$|key|serial|readme') {
                    $reader = New-Object System.IO.StreamReader($entry.Open())
                    $text = $reader.ReadToEnd()
                    $reader.Close()
                    Show-KeyLines -text $text -source ($zipPath + ' -> ' + $entry.FullName)
                }
            }
            $zip.Dispose()
        } catch {
            Write-Host ("Could not read zip: " + $zipPath)
        }
    }
}

Write-Host ""
if (-not $found) {
    Write-Host "No game key found in the folder or registry."
    Write-Host "Next places to look:"
    Write-Host "  - Back of the original CD case / manual (printed as XXXX-XXXX-XXXX-XXXX-XXXX)"
    Write-Host "  - Purchase email from EA, Amazon, or a key shop"
    Write-Host "  - Another PC where the game was installed (repeat this script there)"
}

Write-Host ""
Write-Host "Done. Copy everything above and paste it into the chat if you want help reading it."
