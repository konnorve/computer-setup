# Computer setup

## macOS

Both profiles install Homebrew and Miniforge, create [`analysis`](analysis.yaml) if missing, and **reset Dock pins on every run**.

**[Full](all.Brewfile)** includes Codex CLI, GitHub CLI (`gh`) and Tailscale.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/main.sh) && bash -c "$setup"
```

**[Lean](lean.Brewfile)** installs 1Password, Firefox and Zoom.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/main.sh) && bash -c "$setup" -- lean
```

Activate the environment in a new terminal.

```bash
conda activate analysis
```

### Tailscale (full)

Sign in to Tailscale, then choose **Settings → CLI integration → Show me how → Install Now**.
The app provides `/usr/local/bin/tailscale`. Skip the separate Homebrew formula.

```bash
type -a tailscale && tailscale status
```

### Dock

Pinned apps are Finder, Firefox, Calendar, System Settings, Terminal and Spotify (if installed).
Recent apps are hidden. Open apps, folders and Trash still appear.

Apply [only the Dock layout](dock.sh) with Firefox already installed.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/dock.sh) && bash -c "$setup"
```

To hide red badges, open Notifications, select each app and turn off **Badge application icon**.

```bash
open 'x-apple.systempreferences:com.apple.Notifications-Settings.extension'
```

## Ubuntu Desktop

[Setup](ubuntu.sh) requires GNOME, x86-64 and `curl`. It installs apps, applies WhiteSur and swaps Ctrl and Super.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/ubuntu.sh) && bash -c "$setup"
```

Log out and back in, then connect Tailscale.

```bash
sudo tailscale up
```

## Windows cleanup

Download the [script](cleanup_old_files.ps1) in PowerShell.

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/konnorve/computer-setup/main/cleanup_old_files.ps1 -OutFile .\cleanup_old_files.ps1
```

**Preview** empty subfolders and files last modified over a year ago
(`.tif`, `.tiff`, `.pos`, `.pos~`, `.json`, `.index`, `.txt`, `.zip`, `.png`, `.jpg`). Replace the example paths.

```powershell
.\cleanup_old_files.ps1 -Directories 'E:\Imaging', 'F:\OldData'
```

**Delete permanently** after reviewing the preview. This rescans the same paths and bypasses the Recycle Bin.

```powershell
.\cleanup_old_files.ps1 -Directories 'E:\Imaging', 'F:\OldData' -Delete
```
