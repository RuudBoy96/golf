# Golf — Tiger Woods PGA Tour 2004

This cloud agent **cannot open** `C:\Users\Karen\Downloads\PGA 2004`. That path is on the Windows PC named for Karen. This session runs on a remote Linux machine with no `C:` drive.

To inspect the files, either:

1. Run this chat in **Cursor Desktop on that PC** (local files are then visible), or
2. Zip the folder and attach it here, or
3. Run the finder script below on that PC and paste the output.

## Find the game code on the PC

The CD key is often **not** in the Downloads folder. EA asked for it during install and then stored it in the Windows registry. The printed copy is on the **CD case / manual**.

### Fastest check (paste into PowerShell on Karen’s PC)

Press Start, type `powershell`, open **Windows PowerShell**, paste this whole block, press Enter:

```powershell
$folder = 'C:\Users\Karen\Downloads\PGA 2004'
Write-Host '--- registry ---'
Get-ChildItem HKLM:\SOFTWARE, HKLM:\SOFTWARE\WOW6432Node, HKCU:\SOFTWARE -Recurse -ErrorAction SilentlyContinue |
  Where-Object { $_.PSChildName -eq 'ergc' } |
  ForEach-Object {
    $v = (Get-Item $_.PSPath).GetValue('')
    Write-Host $_.Name
    Write-Host $v
  }
Write-Host '--- folder files ---'
Get-ChildItem -LiteralPath $folder -Recurse -ErrorAction SilentlyContinue |
  Select-Object FullName, Length |
  Format-Table -AutoSize
Write-Host '--- text that looks like a key ---'
Get-ChildItem -LiteralPath $folder -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -match '\.(txt|nfo|ini|cfg|html|htm)$' } |
  ForEach-Object {
    Select-String -LiteralPath $_.FullName -Pattern 'serial|cd.?key|[A-Z0-9]{4}(-[A-Z0-9]{4}){4}' |
      ForEach-Object { $_.Line }
  }
```

If a registry value looks like `ABCD1234EFGH5678IJKL`, add dashes: `ABCD-1234-EFGH-5678-IJKL`.

Or run `scripts/find-pga-game-code.ps1` from this repo (same searches, plus zip files).

### If that still finds nothing

- Back of the original **CD sleeve or manual**
- Purchase email from EA / Amazon / a key shop
- Another PC that already had the game installed (the registry search works there)

Typical key shape: `XXXX-XXXX-XXXX-XXXX-XXXX` (five groups of four).

## Install on the PC (game you already have)

Tiger Woods PGA Tour 2004 is an EA Sports disc game from 2003. Use **your own installer** in that Downloads folder.

1. Open `C:\Users\Karen\Downloads\PGA 2004`.
2. Double-click `setup.exe` or `autorun.exe`. If Windows blocks it, right-click → **Run as administrator**.
3. When asked for a CD / product key, paste the key you found in step 4 above.
4. Choose **Full Install** if offered (needed so you are not prompted for discs later).
5. If there are multiple disc images (`Disc1`, `Disc2`, `Disc3`, or `.iso` files), mount or switch to the next image when the installer asks.

Default install location on that PC is usually:

`C:\Program Files (x86)\EA Sports\Tiger Woods PGA TOUR 2004`

or

`C:\Program Files\EA SPORTS\Tiger Woods PGA TOUR 2004`

Launch from the Start menu shortcut or `TW2004.exe` in the game’s `Bin` folder.

## Windows 10 / 11 compatibility

This game is old (SafeDisc / DirectX 9). If it installs but will not start:

1. Right-click `TW2004.exe` → **Properties** → **Compatibility**
2. Enable **Run this program in compatibility mode for: Windows XP (Service Pack 3)**
3. Enable **Run this program as an administrator**
4. Enable **Disable fullscreen optimizations**
5. Apply, then launch

If the installer or game still refuses to run because Windows removed SafeDisc support, the supported way to play a disc you own is a **Windows XP virtual machine** (for example VirtualBox) with the installer from that Downloads folder — not a downloaded crack.

## What to send if you want this agent to search the files

On Karen’s PC, open PowerShell **in that folder** and paste:

```powershell
Get-ChildItem -LiteralPath 'C:\Users\Karen\Downloads\PGA 2004' -Recurse |
  Select-Object FullName, Length |
  Format-Table -AutoSize
```

Then paste the listing into this chat (redact any key you do not want stored in git).
