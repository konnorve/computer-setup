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

### After installation

On **lean**, skip steps marked **full**. You can use local analysis as soon as step 3 works.

1. **Unlock 1Password.** Keep a signed-in device or your Emergency Kit handy. Confirm your vaults have synced.

2. **Set up Firefox.** Add [1Password for Firefox](https://addons.mozilla.org/en-US/firefox/addon/1password-x-password-manager/). Make Firefox the default if you want login links to open there. Test autofill by signing in to your email or SSO account.

3. **Open a new Terminal window.** Check Homebrew and Conda. If `brew` is missing, follow Homebrew’s printed `shellenv` instructions.

   ```bash
   brew --version && conda --version
   ```

4. **Connect Tailscale (full).** Allow the system extension and VPN configuration. Sign in with the account you use on your other devices.

   In Tailscale, choose **Settings → CLI integration → Show me how → Install Now**. Skip the separate Homebrew formula. Check that `/usr/local/bin/tailscale` appears first.

   ```bash
   type -a tailscale && tailscale status
   ```

   Try a private service you use. If the Mac needs approval, continue with the other steps and retry after approval.

5. **Sign in to GitHub (full).** Confirm the active account before cloning private repositories. Check your [Git name and email](https://docs.github.com/en/get-started/git-basics/set-up-git) before your first commit.

   ```bash
   gh auth login --web && gh auth status
   ```

6. **Sign in to Codex (full).** Choose your ChatGPT account. This login is independent of GitHub.

   ```bash
   codex login && codex login status
   ```

7. **Check local analysis.** Start JupyterLab from your project folder, then run `import scanpy, xarray, zarr` in a notebook cell.

   ```bash
   conda activate analysis && jupyter lab
   ```

8. **Finish the desktop.** [Test Zoom](https://zoom.us/test) with your camera, microphone and screen sharing. On **full**, grant Rectangle Accessibility access, activate Office and sign in to Spotify.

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
