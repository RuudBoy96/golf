# Search Karen's PGA 2004 Downloads folder for a product/CD key and installer.
# Run on the Windows PC (not in Cursor Cloud):
#   powershell -ExecutionPolicy Bypass -File .\scripts\find-pga-game-code.ps1

$folder = 'C:\Users\Karen\Downloads\PGA 2004'

Write-Host "Looking in: $folder"
Write-Host ""

if (-not (Test-Path -LiteralPath $folder)) {
    Write-Host "That folder was not found."
    Write-Host "Check File Explorer for a similar name, such as:"
    Write-Host "  C:\Users\Karen\Downloads\PGA 2004"
    Write-Host "  C:\Users\Karen\Downloads\golf pga"
    Get-ChildItem -LiteralPath 'C:\Users\Karen\Downloads' -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match 'pga|golf|tiger|2004' } |
        ForEach-Object { Write-Host ("  found: " + $_.FullName) }
    exit 1
}

Write-Host "=== Files in the folder ==="
Get-ChildItem -LiteralPath $folder -Recurse -File -ErrorAction SilentlyContinue |
    Select-Object FullName, Length, LastWriteTime |
    Format-Table -AutoSize

$installers = Get-ChildItem -LiteralPath $folder -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^(setup|install|autorun).*\.(exe|msi)$' -or $_.Extension -in '.iso', '.img', '.bin' }

Write-Host "=== Likely installers / discs ==="
if ($installers) {
    $installers | ForEach-Object { Write-Host $_.FullName }
} else {
    Write-Host "No setup.exe / ISO files found by name. Check the file list above."
}

Write-Host ""
Write-Host "=== Possible game / CD keys ==="
$keyPattern = '(?i)(cd[\s-]?key|serial|product[\s-]?key|registration|reg[\s-]?code)|\b[A-Z0-9]{4,5}(?:-[A-Z0-9]{4,5}){3,5}\b'
$hits = @()
Get-ChildItem -LiteralPath $folder -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -match '\.(txt|nfo|ini|cfg|html|htm|rtf|log|doc|csv)$' -or $_.Name -match '(?i)key|serial|readme|cd' } |
    ForEach-Object {
        try {
            $text = Get-Content -LiteralPath $_.FullName -Raw -ErrorAction Stop
        } catch {
            return
        }
        if ($text -match $keyPattern) {
            $hits += $_.FullName
            Write-Host ""
            Write-Host ("--- " + $_.FullName + " ---")
            ($text -split "`r?`n") |
                Where-Object { $_ -match $keyPattern } |
                Select-Object -First 20 |
                ForEach-Object { Write-Host $_ }
        }
    }

if (-not $hits) {
    Write-Host "No serial-style text found. Look on the original CD sleeve, EA account email, or a .txt/.nfo in this folder."
}

Write-Host ""
Write-Host "Done."
