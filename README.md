# Golf — Tiger Woods PGA Tour 2004

This cloud agent **cannot open** `C:\Users\Karen\Downloads\PGA 2004`. That path is on the Windows PC named for Karen. This session runs on a remote Linux machine with no `C:` drive.

To inspect the files, either:

1. Run this chat in **Cursor Desktop on that PC** (local files are then visible), or
2. Zip the folder and attach it here, or
3. Run the finder script below on that PC and paste the output.

## Find the game code on the PC

1. Open File Explorer.
2. Go to `C:\Users\Karen\Downloads\PGA 2004`.
3. Look for `.txt`, `.nfo`, `readme`, or files named like `serial` / `cdkey`.
4. Or run this in **PowerShell on that PC**:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\find-pga-game-code.ps1
```

If you copied this repo somewhere else, still point the script at Karen’s folder (that path is already the default).

Typical CD-key shape for this era: groups of letters/numbers separated by dashes, such as `XXXX-XXXX-XXXX-XXXX-XXXX`.

Also check:

- The original disc sleeve / jewel case
- An EA or retailer purchase email
- A `serial.txt` / `readme.txt` next to `setup.exe`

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
